package database

import (
	"os"
	"path/filepath"
	"strings"
	"sync"
	"testing"

	"github.com/Mr-huzhifei/Huzfvpn/v3/internal/database/model"
)

func TestMergeDuplicateClientGroupsPreservesCanonicalState(t *testing.T) {
	initMigrateDB(t)
	tx := GetDB()
	if err := tx.Exec("DROP INDEX IF EXISTS idx_client_groups_name_folded").Error; err != nil {
		t.Fatalf("drop folded index for legacy fixture: %v", err)
	}
	first := model.ClientGroup{Name: "VIP", ResetUp: 10, ResetDown: 5}
	second := model.ClientGroup{Name: "vip ", ResetUp: 20, ResetDown: 7}
	if err := tx.Create(&first).Error; err != nil {
		t.Fatal(err)
	}
	if err := tx.Create(&second).Error; err != nil {
		t.Fatal(err)
	}
	if err := tx.Create(&model.ClientRecord{Email: "a@x", Group: "vip", Enable: true}).Error; err != nil {
		t.Fatal(err)
	}
	if err := tx.Create(&model.ClientRecord{Email: "b@x", Group: " VIP ", Enable: true}).Error; err != nil {
		t.Fatal(err)
	}
	if err := tx.Create(&model.Host{GroupId: "hg", Remark: "Host group"}).Error; err != nil {
		t.Fatal(err)
	}
	if err := tx.Create(&model.HostGroupClientGroup{HostGroupId: "hg", ClientGroupId: second.Id}).Error; err != nil {
		t.Fatal(err)
	}
	if err := mergeDuplicateClientGroups(); err != nil {
		t.Fatalf("mergeDuplicateClientGroups: %v", err)
	}
	var groups []model.ClientGroup
	if err := tx.Order("id").Find(&groups).Error; err != nil {
		t.Fatal(err)
	}
	if len(groups) != 1 || groups[0].Name != "VIP" || groups[0].ResetUp != 30 || groups[0].ResetDown != 12 {
		t.Fatalf("merged groups = %+v, want canonical VIP with merged baselines 30/12", groups)
	}
	var clients []model.ClientRecord
	if err := tx.Order("email").Find(&clients).Error; err != nil {
		t.Fatal(err)
	}
	for _, client := range clients {
		if client.Group != "VIP" {
			t.Fatalf("client %s group = %q, want VIP", client.Email, client.Group)
		}
	}
	var binding model.HostGroupClientGroup
	if err := tx.First(&binding).Error; err != nil || binding.ClientGroupId != first.Id {
		t.Fatalf("host binding = %+v, err %v; want canonical group %d", binding, err, first.Id)
	}
	if err := tx.Create(&model.ClientGroup{Name: "vIp"}).Error; err == nil {
		t.Fatal("case-insensitive unique index allowed a duplicate client group")
	}
}

func TestEnsureClientGroupConcurrentCaseVariantsResolveToOneGroup(t *testing.T) {
	initMigrateDB(t)
	const requests = 8
	start := make(chan struct{})
	ids := make(chan int, requests)
	errs := make(chan error, requests)
	var wg sync.WaitGroup
	for i := 0; i < requests; i++ {
		wg.Add(1)
		go func(i int) {
			defer wg.Done()
			<-start
			tx := GetDB().Begin()
			if tx.Error != nil {
				errs <- tx.Error
				return
			}
			name := "Team"
			if i%2 == 1 {
				name = "team"
			}
			group, err := EnsureClientGroup(tx, name)
			if err != nil {
				_ = tx.Rollback().Error
				errs <- err
				return
			}
			if err := tx.Commit().Error; err != nil {
				errs <- err
				return
			}
			ids <- group.Id
		}(i)
	}
	close(start)
	wg.Wait()
	close(ids)
	close(errs)
	for err := range errs {
		t.Fatalf("concurrent EnsureClientGroup: %v", err)
	}
	canonicalIDs := map[int]struct{}{}
	for id := range ids {
		canonicalIDs[id] = struct{}{}
	}
	if len(canonicalIDs) != 1 {
		t.Fatalf("concurrent case variants resolved to %d IDs: %v", len(canonicalIDs), canonicalIDs)
	}
	var count int64
	if err := GetDB().Model(&model.ClientGroup{}).Count(&count).Error; err != nil {
		t.Fatal(err)
	}
	if count != 1 {
		t.Fatalf("client group rows = %d, want one canonical row", count)
	}
}

func TestEnsureClientGroupRows_CreatesMissingAndCanonicalizes(t *testing.T) {
	initMigrateDB(t)
	db := GetDB()
	if err := db.Create(&model.ClientRecord{Email: "a@x", Group: "VIP", Enable: true}).Error; err != nil {
		t.Fatalf("create client a: %v", err)
	}
	if err := db.Create(&model.ClientRecord{Email: "b@x", Group: "vip", Enable: true}).Error; err != nil {
		t.Fatalf("create client b: %v", err)
	}

	if err := EnsureClientGroupRows(); err != nil {
		t.Fatalf("EnsureClientGroupRows: %v", err)
	}
	var groups []model.ClientGroup
	if err := db.Order("id ASC").Find(&groups).Error; err != nil {
		t.Fatalf("load groups: %v", err)
	}
	if len(groups) != 1 || groups[0].Name != "VIP" {
		t.Fatalf("groups = %+v, want one canonical VIP", groups)
	}
	var clients []model.ClientRecord
	if err := db.Order("email ASC").Find(&clients).Error; err != nil {
		t.Fatalf("load clients: %v", err)
	}
	for _, client := range clients {
		if client.Group != "VIP" {
			t.Fatalf("client %s group = %q, want VIP", client.Email, client.Group)
		}
	}

	if err := EnsureClientGroupRows(); err != nil {
		t.Fatalf("second EnsureClientGroupRows: %v", err)
	}
	var count int64
	if err := db.Model(&model.ClientGroup{}).Count(&count).Error; err != nil {
		t.Fatalf("count groups: %v", err)
	}
	if count != 1 {
		t.Fatalf("second run created a duplicate: %d", count)
	}
}

func TestEnsureClientGroupRows_UpgradeExistingDB(t *testing.T) {
	dbPath := filepath.Join(t.TempDir(), "x-ui.db")
	if err := InitDB(dbPath); err != nil {
		t.Fatalf("InitDB: %v", err)
	}
	if err := GetDB().Create(&model.ClientRecord{Email: "legacy@x", Group: "Legacy", Enable: true}).Error; err != nil {
		t.Fatalf("create client: %v", err)
	}
	if err := CloseDB(); err != nil {
		t.Fatalf("CloseDB: %v", err)
	}
	if err := InitDB(dbPath); err != nil {
		t.Fatalf("reopen InitDB: %v", err)
	}
	t.Cleanup(func() { _ = CloseDB() })

	var group model.ClientGroup
	if err := GetDB().Where("name = ?", "Legacy").First(&group).Error; err != nil {
		t.Fatalf("reopen did not create the missing group row: %v", err)
	}
}

func TestPruneHostGroupClientGroups(t *testing.T) {
	initMigrateDB(t)
	db := GetDB()
	inbound := seedInboundWithStream(t, "prune", 4599, `{"network":"tcp","security":"none"}`)
	if err := db.Create(&model.Host{GroupId: "live", InboundId: inbound.Id, Remark: "L", Address: "live.example.com"}).Error; err != nil {
		t.Fatalf("create host: %v", err)
	}
	group := &model.ClientGroup{Name: "VIP"}
	if err := db.Create(group).Error; err != nil {
		t.Fatalf("create group: %v", err)
	}
	for _, hostGroup := range []string{"live", "gone"} {
		if err := db.Create(&model.HostGroupClientGroup{HostGroupId: hostGroup, ClientGroupId: group.Id}).Error; err != nil {
			t.Fatalf("create binding %s: %v", hostGroup, err)
		}
	}
	if err := PruneHostGroupClientGroups(); err != nil {
		t.Fatalf("PruneHostGroupClientGroups: %v", err)
	}
	var ids []string
	if err := db.Model(&model.HostGroupClientGroup{}).Pluck("host_group_id", &ids).Error; err != nil {
		t.Fatalf("load bindings: %v", err)
	}
	if len(ids) != 1 || ids[0] != "live" {
		t.Fatalf("bindings = %v, want only live", ids)
	}
}

func TestEnsureClientGroupRows_Postgres(t *testing.T) {
	if strings.TrimSpace(os.Getenv("XUI_DB_DSN")) == "" || os.Getenv("XUI_DB_TYPE") != "postgres" {
		t.Skip("set XUI_DB_TYPE=postgres and XUI_DB_DSN to run the postgres test")
	}
	if err := InitDB(""); err != nil {
		t.Fatalf("InitDB: %v", err)
	}
	t.Cleanup(func() { _ = CloseDB() })
	GetDB().Exec("TRUNCATE TABLE clients, client_groups RESTART IDENTITY CASCADE")
	if err := GetDB().Create(&model.ClientRecord{Email: "pg@x", Group: "PgGroup", Enable: true}).Error; err != nil {
		t.Fatalf("create client: %v", err)
	}
	if err := EnsureClientGroupRows(); err != nil {
		t.Fatalf("EnsureClientGroupRows: %v", err)
	}
	var group model.ClientGroup
	if err := GetDB().Where("name = ?", "PgGroup").First(&group).Error; err != nil {
		t.Fatalf("group not created: %v", err)
	}
}
