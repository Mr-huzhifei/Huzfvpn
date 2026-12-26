package job

import (
	"encoding/json"
	"net"
	"net/http"
	"net/http/httptest"
	"path/filepath"
	"slices"
	"sync/atomic"
	"testing"
	"time"

	"github.com/Mr-huzhifei/Huzfvpn/v3/internal/database"
	"github.com/Mr-huzhifei/Huzfvpn/v3/internal/database/dbtest"
	"github.com/Mr-huzhifei/Huzfvpn/v3/internal/database/model"
	"github.com/Mr-huzhifei/Huzfvpn/v3/internal/testpg"
	"github.com/Mr-huzhifei/Huzfvpn/v3/internal/util/wirecodec"
	"github.com/Mr-huzhifei/Huzfvpn/v3/internal/web/runtime"
	"github.com/Mr-huzhifei/Huzfvpn/v3/internal/web/service"
	"github.com/Mr-huzhifei/Huzfvpn/v3/internal/xray"
)

func TestSelectedNodeKeepsInboundServedUnderAnotherTag(t *testing.T) {
	const peerGuid = "renaming-peer"
	const settings = `{"clients":[{"id":"11111111-1111-4111-8111-111111111111","email":"kept@x","enable":true}]}`
	for _, tc := range []struct {
		name, caps, origin string
		shadow             *model.Inbound
		twinPort           int
		want               []string
	}{
		{name: "legacy snapshot", origin: peerGuid, want: []string{"desired", "steady"}},
		{name: "compact snapshot", caps: wirecodec.CapTrafficSnapshot, origin: peerGuid, want: []string{"desired", "steady"}},
		{name: "inbound of another origin", origin: "forwarded-from-elsewhere", want: []string{"steady"}},
		{
			name: "a deselected inbound stays out after a rename", origin: peerGuid,
			shadow: &model.Inbound{Tag: "deselected", OriginNodeGuid: peerGuid, Enable: true},
			want:   []string{"desired", "deselected", "steady"},
		},
		{
			name: "a row the node never reported takes over nothing", origin: peerGuid,
			shadow: &model.Inbound{Tag: "planned"},
			want:   []string{"desired", "planned", "steady"},
		},
		{name: "two candidates for the renamed inbound stop the sync", origin: peerGuid, twinPort: 18443, want: []string{"desired", "steady"}},
		{name: "an inbound beside a selected one still reported stays out", origin: peerGuid, twinPort: 18445, want: []string{"desired", "steady"}},
	} {
		t.Run(tc.name, func(t *testing.T) {
			cleanup, err := testpg.IsolatePackage("node_rename")
			if err != nil {
				t.Fatal(err)
			}
			t.Cleanup(cleanup)
			dbtest.InitDB(t, filepath.Join(t.TempDir(), "master.db"))
			db := database.GetDB()
			service.StartTrafficWriter()
			t.Cleanup(service.StopTrafficWriter)
			mgr := runtime.NewManager(runtime.LocalDeps{})
			runtime.SetManager(mgr)
			t.Cleanup(func() { runtime.SetManager(nil) })

			renamed := &model.Inbound{Id: 41, Tag: "renamed-on-node", Port: 18443, Protocol: model.VLESS, Enable: true, Settings: settings}
			outside := &model.Inbound{Id: 42, Tag: "outside-selection", Port: 18444, Protocol: model.VLESS, Enable: true, Up: 7, Settings: `{"clients":[]}`}
			steady := &model.Inbound{Id: 43, Tag: "steady", Port: 18445, Protocol: model.VLESS, Enable: true, Settings: `{"clients":[]}`}
			served := []*model.Inbound{renamed, outside, steady}
			if tc.twinPort != 0 {
				served = slices.Insert(served, 0, &model.Inbound{
					Id: 44, Tag: "twin-outside-selection", Port: tc.twinPort, Protocol: model.VLESS, Enable: true, Up: 7,
					Settings: `{"clients":[{"id":"22222222-2222-4222-8222-222222222222","email":"twin@x","enable":true}]}`,
				})
			}
			var cold, warm atomic.Bool
			server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
				w.Header().Set(wirecodec.CapsHeader, tc.caps)
				var obj any = []any{}
				switch r.URL.Path {
				case "/panel/api/inbounds/list":
					listed := slices.Clone(served)
					withStats := *renamed
					withStats.ClientStats = []xray.ClientTraffic{{InboundId: 41, Email: "kept@x", Enable: true}}
					listed[slices.Index(listed, renamed)] = &withStats
					obj = listed
				case "/panel/api/inbounds/trafficSnapshot":
					if tc.caps == "" {
						http.NotFound(w, r)
						return
					}
					wire := runtime.NodeTrafficSnapshotV1{
						Version: 1, Revision: "renamed",
						InboundTraffic: []runtime.NodeInboundTraffic{{ID: 41}, {ID: 42, Up: 7}, {ID: 43}},
						Clients:        []runtime.NodeClientTraffic{{ID: 1, InboundID: 41, Email: "kept@x", Enable: true}},
					}
					if r.URL.Query().Get("revision") == "" {
						cold.Store(true)
						wire.Structure = &runtime.NodeSnapshotStructure{
							Inbounds:    served,
							Attachments: []runtime.NodeSnapshotAttachment{{InboundID: 41, Email: "kept@x"}},
						}
					} else {
						warm.Store(true)
					}
					obj = wire
				}
				if err := json.NewEncoder(w).Encode(map[string]any{"success": true, "obj": obj}); err != nil {
					t.Error(err)
				}
			}))
			t.Cleanup(server.Close)
			addr := server.Listener.Addr().(*net.TCPAddr)
			node := &model.Node{
				Name: "renaming", Guid: peerGuid, Scheme: "http", Address: addr.IP.String(), Port: addr.Port,
				BasePath: "/", ApiToken: "fixture", AllowPrivateAddress: true, Enable: true, TlsVerifyMode: "verify",
				Status: "online", InboundsAdoptedAt: 1, InboundSyncMode: "selected", InboundTags: []string{"desired", "steady", "planned"},
			}
			if err := db.Create(node).Error; err != nil {
				t.Fatal(err)
			}
			if tc.shadow != nil {
				tc.shadow.UserId, tc.shadow.NodeID, tc.shadow.Port, tc.shadow.Protocol = 1, &node.Id, 18444, model.VLESS
				if err := db.Create(tc.shadow).Error; err != nil {
					t.Fatal(err)
				}
			}
			central := &model.Inbound{
				UserId: 1, NodeID: &node.Id, OriginNodeGuid: tc.origin, Tag: "desired", Port: 18443,
				Protocol: model.VLESS, Enable: true, Settings: settings,
			}
			if err := db.Create(central).Error; err != nil {
				t.Fatal(err)
			}
			if err := db.Create(&model.Inbound{
				UserId: 1, NodeID: &node.Id, OriginNodeGuid: peerGuid, Tag: "steady", Port: 18445,
				Protocol: model.VLESS, Enable: true, Settings: `{"clients":[]}`,
			}).Error; err != nil {
				t.Fatal(err)
			}
			if err := (&service.ClientService{}).SyncInbound(db, central.Id, []model.Client{{
				ID: "11111111-1111-4111-8111-111111111111", Email: "kept@x", Enable: true,
			}}); err != nil {
				t.Fatal(err)
			}

			job := NewNodeTrafficSyncJob()
			t.Cleanup(job.Close)
			polls := &nodePollState{}
			for range 3 {
				if err := db.First(node, node.Id).Error; err != nil {
					t.Fatal(err)
				}
				job.syncOne(t.Context(), mgr, node, false, false, 5*time.Second,
					job.inboundService.BeginNodeOnlinePoll(node.Id), polls, 0)
				if polls.lastAccounting.IsZero() != (tc.twinPort == renamed.Port) {
					t.Fatalf("unexpected merge outcome: last accounting %v", polls.lastAccounting)
				}
			}
			if tc.caps != "" && (!cold.Load() || !warm.Load()) {
				t.Fatalf("compact snapshot not exercised: cold=%t warm=%t", cold.Load(), warm.Load())
			}

			var tags []string
			if err := db.Model(&model.Inbound{}).Where("node_id = ?", node.Id).Order("port").Pluck("tag", &tags).Error; err != nil {
				t.Fatal(err)
			}
			var attached []string
			if err := db.Table("client_inbounds ci").Joins("JOIN clients c ON c.id = ci.client_id").
				Where("ci.inbound_id = ?", central.Id).Pluck("c.email", &attached).Error; err != nil {
				t.Fatal(err)
			}
			var accounted int64
			if err := db.Model(&model.Inbound{}).Where("node_id = ?", node.Id).Select("COALESCE(SUM(up), 0)").Scan(&accounted).Error; err != nil {
				t.Fatal(err)
			}
			wantAttached := []string{"kept@x"}
			if !slices.Contains(tc.want, "desired") {
				wantAttached = nil
			}
			if !slices.Equal(tags, tc.want) || !slices.Equal(attached, wantAttached) || accounted != 0 {
				t.Fatalf("master holds inbounds %v, clients %v on the renamed one, %d bytes from outside the selection; want %v with %v",
					tags, attached, accounted, tc.want, wantAttached)
			}
		})
	}
}
