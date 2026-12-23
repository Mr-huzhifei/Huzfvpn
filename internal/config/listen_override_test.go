package config

import "testing"

func TestGetListenOverrides(t *testing.T) {
	tests := []struct {
		name       string
		value      string
		wantListen string
		configured bool
		wantErr    bool
	}{
		{name: "empty", value: ""},
		{name: "ipv4 loopback", value: "127.0.0.1", wantListen: "127.0.0.1", configured: true},
		{name: "ipv6 loopback", value: "::1", wantListen: "::1", configured: true},
		{name: "surrounding whitespace", value: " 127.0.0.1 ", wantListen: "127.0.0.1", configured: true},
		{name: "hostname", value: "localhost", configured: true, wantErr: true},
		{name: "cidr", value: "0.0.0.0/0", configured: true, wantErr: true},
		{name: "port included", value: "127.0.0.1:2053", configured: true, wantErr: true},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			t.Setenv("HUZF_WEB_LISTEN", tt.value)
			t.Setenv("HUZF_SUB_LISTEN", tt.value)
			for name, get := range map[string]func() (string, bool, error){
				"web": GetWebListenOverride,
				"sub": GetSubListenOverride,
			} {
				listen, configured, err := get()
				if listen != tt.wantListen || configured != tt.configured || (err != nil) != tt.wantErr {
					t.Errorf("%s = (%q, %t, %v), want (%q, %t, err=%t)",
						name, listen, configured, err, tt.wantListen, tt.configured, tt.wantErr)
				}
			}
		})
	}
}
