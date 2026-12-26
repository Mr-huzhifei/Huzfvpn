package nodee2e

import (
	"encoding/json"
	"fmt"
	"net/http"
	"testing"
)

func TestSelectedNodeRenameAcrossMasterRestart(t *testing.T) {
	bin := panelBinary(t)
	master := newPanel(t, bin, "rename-master")
	node := newPanel(t, bin, "rename-node")
	token := node.mintToken("rename-link", "node-sync")
	master.start()
	node.start()
	port, steady, outside := freePort(t), freePort(t), freePort(t)
	add := func(label string, listenPort int) inboundView {
		t.Helper()
		node.call(http.MethodPost, "/panel/api/inbounds/add", vlessInbound(label, listenPort, nil, vlessClient(label)))
		inbound, found := node.inboundOnPort(listenPort)
		if !found {
			t.Fatalf("missing node inbound %q", label)
		}
		return inbound
	}
	original := add("staying", port)
	second := add("steady", steady)
	add("outside", outside)
	obj := master.call(http.MethodPost, "/panel/api/nodes/add", map[string]any{
		"name": node.name, "scheme": "http", "address": "127.0.0.1", "port": node.port, "basePath": "/",
		"apiToken": token, "enable": true, "allowPrivateAddress": true, "inboundSyncMode": "selected",
		"inboundTags": []string{original.Tag, second.Tag},
	})
	var enrolled struct {
		ID int `json:"id"`
	}
	if err := json.Unmarshal(obj, &enrolled); err != nil || enrolled.ID == 0 {
		t.Fatalf("node enrollment failed: %v", err)
	}
	panels := pair{t: t, master: master, node: node, nodeID: enrolled.ID}
	var before inboundView
	eventually(t, settleTimeout, "initial selection", func() (bool, string) {
		var found bool
		before, found = panels.masterInbound(port)
		_, other := panels.masterInbound(steady)
		return found && other && before.client("staying") != nil, "waiting for both selected inbounds"
	})
	master.stop()
	var row map[string]any
	if err := json.Unmarshal(node.call(http.MethodGet, fmt.Sprintf("/panel/api/inbounds/get/%d", original.Id), nil), &row); err != nil {
		t.Fatal(err)
	}
	row["tag"] = "renamed-on-node"
	node.call(http.MethodPost, fmt.Sprintf("/panel/api/inbounds/update/%d", original.Id), row)
	if renamed, found := node.inboundOnPort(port); !found || renamed.Tag != row["tag"] {
		t.Fatalf("node did not apply the rename: %q", renamed.Tag)
	}
	node.call(http.MethodPost, "/panel/api/clients/add", map[string]any{
		"client": vlessClient("node-only"), "inboundIds": []int{original.Id},
	})
	master.start()
	eventually(t, settleTimeout, "renamed inbound after restart", func() (bool, string) {
		after, found := panels.masterInbound(port)
		return found && after.Id == before.Id && after.Tag == before.Tag && hasAll(after.emails(), "staying", "node-only"),
			fmt.Sprintf("found=%t id=%d tag=%q clients=%v", found, after.Id, after.Tag, after.emails())
	})
	if _, imported := panels.masterInbound(outside); imported {
		t.Fatal("imported an unselected inbound")
	}
}
