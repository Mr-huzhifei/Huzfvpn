//go:build !linux

package sys

import (
	"time"

	"github.com/shirou/gopsutil/v4/mem"
)

func ReadSwap() (uint64, uint64, error) {
	info, err := mem.SwapMemory()
	if err != nil {
		return 0, 0, err
	}
	return info.Used, info.Total, nil
}

type LXCReader struct{}

func (r *LXCReader) Read(now time.Time) (*LXCStats, error) { return nil, nil }
func (r *LXCReader) UseScopedHistory() bool                { return false }
