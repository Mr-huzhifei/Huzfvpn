package service

import (
	"testing"

	"github.com/Mr-huzhifei/Huzfvpn/v3/internal/database/model"
)

func TestGetListenHonorsEnvOverride(t *testing.T) {
	setupConflictDB(t)
	seedPanelSettings(t, map[string]string{"webListen": "192.0.2.10", "subListen": "192.0.2.11"})
	t.Setenv("HUZF_WEB_LISTEN", "127.0.0.1")
	t.Setenv("HUZF_SUB_LISTEN", "::1")

	s := &SettingService{}
	if got, err := s.GetListen(); err != nil || got != "127.0.0.1" {
		t.Fatalf("GetListen() = (%q, %v), want (127.0.0.1, nil)", got, err)
	}
	if got, err := s.GetSubListen(); err != nil || got != "::1" {
		t.Fatalf("GetSubListen() = (%q, %v), want (::1, nil)", got, err)
	}
}

func TestGetListenRejectsInvalidEnvOverride(t *testing.T) {
	setupConflictDB(t)
	t.Setenv("HUZF_WEB_LISTEN", "localhost")
	t.Setenv("HUZF_SUB_LISTEN", "0.0.0.0/0")

	s := &SettingService{}
	if got, err := s.GetListen(); err == nil || got != "" {
		t.Fatalf("GetListen() = (%q, %v), want error", got, err)
	}
	if got, err := s.GetSubListen(); err == nil || got != "" {
		t.Fatalf("GetSubListen() = (%q, %v), want error", got, err)
	}
}

func TestPanelListenersUseListenEnvOverrides(t *testing.T) {
	t.Setenv("HUZF_WEB_LISTEN", "127.0.0.1")
	t.Setenv("HUZF_SUB_LISTEN", "")
	values := map[string]string{"webListen": "192.0.2.10", "webPort": "2053", "subEnable": "false"}
	listeners, err := panelListenersFrom(func(key string) (string, error) { return values[key], nil })
	if err != nil {
		t.Fatalf("panelListenersFrom: %v", err)
	}
	if len(listeners) != 1 || listeners[0].bind.listen != "127.0.0.1" {
		t.Fatalf("listeners = %+v, want web listener on 127.0.0.1", listeners)
	}
	loopback := &model.Inbound{Port: 2053, Protocol: model.VLESS, Listen: "127.0.0.1", StreamSettings: rawTCPStream, Settings: vlessNoUsers}
	if !listeners[0].claims(loopback) {
		t.Fatalf("web listener on 127.0.0.1 does not claim loopback inbound: %+v", listeners[0])
	}
	stored := &model.Inbound{Port: 2053, Protocol: model.VLESS, Listen: "192.0.2.10", StreamSettings: rawTCPStream, Settings: vlessNoUsers}
	if listeners[0].claims(stored) {
		t.Fatalf("overridden web listener still claims the stored webListen address")
	}
}

func TestPanelListenersPropagateInvalidListenOverride(t *testing.T) {
	t.Setenv("HUZF_WEB_LISTEN", "not-an-ip")
	values := map[string]string{"webListen": "", "webPort": "2053", "subEnable": "false"}
	if _, err := panelListenersFrom(func(key string) (string, error) { return values[key], nil }); err == nil {
		t.Fatal("panelListenersFrom accepted an invalid HUZF_WEB_LISTEN")
	}
}
