package database

import (
	"errors"
	"path/filepath"
	"testing"

	"gorm.io/gorm"
)

func TestInitHooksRunBeforePublishAndPropagateErrors(t *testing.T) {
	initHooksMu.Lock()
	saved := append([]func(*gorm.DB) error(nil), initHooks...)
	initHooksMu.Unlock()
	t.Cleanup(func() {
		initHooksMu.Lock()
		initHooks = saved
		initHooksMu.Unlock()
		_ = CloseDB()
	})

	var hookDB *gorm.DB
	var publishedDuringHook *gorm.DB
	RegisterInitHook(func(d *gorm.DB) error {
		hookDB = d
		publishedDuringHook = GetDB()
		return nil
	})

	dbPath := filepath.Join(t.TempDir(), "hooks.db")
	if err := InitDB(dbPath); err != nil {
		t.Fatalf("InitDB: %v", err)
	}
	if hookDB == nil {
		t.Fatal("init hook was not invoked during InitDB")
	}
	if publishedDuringHook == hookDB {
		t.Fatal("new DB was already published when init hook ran")
	}
	if got := GetDB(); got != hookDB {
		t.Fatal("published DB after InitDB does not match hook DB")
	}

	hookDB = nil
	if err := OpenInitializedDB(dbPath); err != nil {
		t.Fatalf("OpenInitializedDB: %v", err)
	}
	if hookDB == nil || publishedDuringHook == hookDB || GetDB() != hookDB {
		t.Fatal("OpenInitializedDB must run init hooks before publishing the replacement")
	}

	wantErr := errors.New("hook install failed")
	previous := GetDB()
	if previous == nil {
		t.Fatal("database pool disappeared before failed replacement was attempted")
	}
	var failedPool *gorm.DB
	RegisterInitHook(func(d *gorm.DB) error {
		failedPool = d
		return nil
	})
	RegisterInitHook(func(*gorm.DB) error { return wantErr })
	if err := InitDB(filepath.Join(t.TempDir(), "hooks-fail.db")); !errors.Is(err, wantErr) {
		t.Fatalf("InitDB err = %v, want %v", err, wantErr)
	}
	if GetDB() != previous {
		t.Fatal("failed init hook replaced the previous published pool")
	}
	if err := GetDB().Exec("SELECT 1").Error; err != nil {
		t.Fatalf("previous pool became unusable after failed replacement: %v", err)
	}
	failedSQL, err := failedPool.DB()
	if err != nil {
		t.Fatalf("get failed pool: %v", err)
	}
	if err := failedSQL.Ping(); err == nil || err.Error() != "sql: database is closed" {
		t.Fatalf("failed replacement pool Ping() = %v, want sql: database is closed", err)
	}
	if err := CloseDB(); err != nil {
		t.Fatalf("close retained database pool: %v", err)
	}
}
