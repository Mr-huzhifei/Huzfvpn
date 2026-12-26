package nodee2e

import (
	"encoding/json"
	"fmt"
	"net/http"
	"testing"
)

func TestPendingMasterEditSurvivesNodeRenameAndRestart(t *testing.T) {
	bin := panelBinary(t)
	master := newPanel(t, bin, "delivery-master")
	node := newPanel(t, bin, "delivery-node")
	master.start()
	node.start()
	port := freePort(t)
	node.call(http.MethodPost, "/panel/api/inbounds/add", vlessInbound("initial", port, nil, vlessClient("existing")))
	original, found := node.inboundOnPort(port)
	if !found {
		t.Fatal("node has no initial inbound")
	}
	enrollTrafficNode(t, master, node)
	var imported inboundView
	eventually(t, settleTimeout, "master imports node inbound", func() (bool, string) {
		var ok bool
		imported, ok = master.inboundOnPort(port)
		return ok && imported.NodeID != nil && imported.client("existing") != nil, "waiting for import"
	})
	edit := func(target *panel, id int, field, value string) {
		t.Helper()
		var row map[string]any
		if err := json.Unmarshal(target.call(http.MethodGet, fmt.Sprintf("/panel/api/inbounds/get/%d", id), nil), &row); err != nil {
			t.Fatal(err)
		}
		row[field] = value
		target.call(http.MethodPost, fmt.Sprintf("/panel/api/inbounds/update/%d", id), row)
	}
	node.stop()
	edit(master, imported.Id, "remark", "master-offline-edit")
	master.call(http.MethodPost, "/panel/api/clients/add", map[string]any{
		"client": vlessClient("pending"), "inboundIds": []int{imported.Id},
	})
	master.stop()
	node.start()
	edit(node, original.Id, "tag", "renamed-offline")
	if renamed, ok := node.inboundOnPort(port); !ok || renamed.Tag != "renamed-offline" || renamed.client("pending") != nil {
		t.Fatal("node did not retain its independent state before reconnect")
	}
	master.start()
	panels := pair{t: t, master: master, node: node, nodeID: *imported.NodeID}
	converged := func(row inboundView) bool {
		return row.Remark == "master-offline-edit" && hasAll(row.emails(), "existing", "pending")
	}
	panels.waitNode("pending edit reaches original node inbound", port, func(row inboundView) bool {
		return row.Id == original.Id && converged(row)
	})
	eventually(t, settleTimeout, "master retains original inbound and edits", func() (bool, string) {
		row, ok := panels.masterInbound(port)
		return ok && row.Id == imported.Id && converged(row), fmt.Sprintf("id=%d remark=%q clients=%v", row.Id, row.Remark, row.emails())
	})
}
