package database

import (
	"math"
	"strings"

	"github.com/Mr-huzhifei/Huzfvpn/v3/internal/database/model"

	"gorm.io/gorm"
)

func mergeDuplicateClientGroups() error {
	return db.Transaction(func(tx *gorm.DB) error {
		var groups []model.ClientGroup
		if err := tx.Order("id ASC").Find(&groups).Error; err != nil {
			return err
		}
		canonical := make(map[string]model.ClientGroup, len(groups))
		for _, group := range groups {
			name := strings.TrimSpace(group.Name)
			key := strings.ToLower(name)
			if name == "" {
				if err := tx.Where("client_group_id = ?", group.Id).Delete(&model.HostGroupClientGroup{}).Error; err != nil {
					return err
				}
				if err := tx.Delete(&group).Error; err != nil {
					return err
				}
				continue
			}
			base, exists := canonical[key]
			if !exists {
				if group.Name != name {
					if err := tx.Model(&group).UpdateColumn("name", name).Error; err != nil {
						return err
					}
					group.Name = name
				}
				canonical[key] = group
				continue
			}
			base.ResetUp = saturatingGroupCounterAdd(base.ResetUp, group.ResetUp)
			base.ResetDown = saturatingGroupCounterAdd(base.ResetDown, group.ResetDown)
			if err := tx.Model(&base).Updates(map[string]any{"reset_up": base.ResetUp, "reset_down": base.ResetDown}).Error; err != nil {
				return err
			}
			if err := tx.Model(&model.ClientRecord{}).
				Where("LOWER(TRIM(group_name)) = ?", key).
				UpdateColumn("group_name", base.Name).Error; err != nil {
				return err
			}
			var bindings []model.HostGroupClientGroup
			if err := tx.Where("client_group_id = ?", group.Id).Find(&bindings).Error; err != nil {
				return err
			}
			for _, binding := range bindings {
				var count int64
				if err := tx.Model(&model.HostGroupClientGroup{}).
					Where("host_group_id = ? AND client_group_id = ?", binding.HostGroupId, base.Id).
					Count(&count).Error; err != nil {
					return err
				}
				if count == 0 {
					binding.ClientGroupId = base.Id
					if err := tx.Create(&binding).Error; err != nil {
						return err
					}
				}
			}
			if err := tx.Where("client_group_id = ?", group.Id).Delete(&model.HostGroupClientGroup{}).Error; err != nil {
				return err
			}
			if err := tx.Model(&model.ClientRecord{}).
				Where("LOWER(TRIM(group_name)) = ?", key).
				UpdateColumn("group_name", base.Name).Error; err != nil {
				return err
			}
			if err := tx.Delete(&group).Error; err != nil {
				return err
			}
			canonical[key] = base
		}
		return tx.Exec("CREATE UNIQUE INDEX IF NOT EXISTS idx_client_groups_name_folded ON client_groups (LOWER(TRIM(name)))").Error
	})
}

func saturatingGroupCounterAdd(a, b int64) int64 {
	if b > 0 && a > math.MaxInt64-b {
		return math.MaxInt64
	}
	if b < 0 && a < math.MinInt64-b {
		return math.MinInt64
	}
	return a + b
}
