package service

import "testing"

func TestNodeClientWriteNames(t *testing.T) {
	node := ClientService{FromNodeSync: true}
	local := ClientService{}
	for _, email := range []string{"legacy name", ".", "..", "旧 客户端"} {
		if err := node.validateWriteNames(email, "sub one"); err != nil {
			t.Errorf("node write of %q failed: %v", email, err)
		}
		if err := local.validateWriteNames(email, "valid"); err == nil {
			t.Errorf("local write accepted %q", email)
		}
	}
	for _, value := range []string{" ", "outer ", " left", "a/b", `a\b`, "ab\x00cd", "a\tb", "line\nbreak", "a\x7fb"} {
		if node.validateWriteNames(value, "valid") == nil || node.validateWriteNames("valid", value) == nil {
			t.Errorf("node write accepted %q", value)
		}
	}
	if node.validateWriteNames("", "valid") == nil || local.validateWriteNames("valid", "sub one") == nil {
		t.Fatal("empty name or local legacy subId accepted")
	}
}

func TestValidateClientEmail(t *testing.T) {
	valid := []string{
		"alice",
		"alice@example.com",
		"user-123_test.name",
		"...",
		".alice",
		"alice.",
		"alice..example",
		"имя",
	}
	for _, email := range valid {
		if err := validateClientEmail(email); err != nil {
			t.Errorf("validateClientEmail(%q) = %v, want nil", email, err)
		}
	}

	invalid := []string{
		".",
		"..",
		"i6dui/",
		"a/b",
		"client with spaces",
		"back\\slash",
		"tab\there",
		"new\nline",
		"\x7fdelete",
	}
	for _, email := range invalid {
		if err := validateClientEmail(email); err == nil {
			t.Errorf("validateClientEmail(%q) = nil, want error", email)
		}
	}
}

func TestValidateClientSubID(t *testing.T) {
	valid := []string{
		"",
		"abc123",
		"sub-id_value",
	}
	for _, subID := range valid {
		if err := validateClientSubID(subID); err != nil {
			t.Errorf("validateClientSubID(%q) = %v, want nil", subID, err)
		}
	}

	invalid := []string{
		"a/b",
		"with space",
		"back\\slash",
		"new\nline",
	}
	for _, subID := range invalid {
		if err := validateClientSubID(subID); err == nil {
			t.Errorf("validateClientSubID(%q) = nil, want error", subID)
		}
	}
}
