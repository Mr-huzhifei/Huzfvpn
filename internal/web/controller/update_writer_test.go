package controller

import (
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/gin-contrib/gzip"
	"github.com/gin-gonic/gin"
)

type updateDeadlineRecorder struct {
	*httptest.ResponseRecorder
	deadlines []time.Time
}

func (w *updateDeadlineRecorder) SetWriteDeadline(at time.Time) error {
	w.deadlines = append(w.deadlines, at)
	return nil
}

func TestUpdateWriterBeforeGzip(t *testing.T) {
	const base = "/custom/"
	const prefix = base + "panel/api/server/"
	for _, route := range []string{"installXray/:version", "updateGeofile", "updateGeofile/:fileName", "status"} {
		t.Run(route, func(t *testing.T) {
			router := gin.New()
			router.Use(CaptureUpdateWriter(base), gzip.Gzip(gzip.DefaultCompression))
			router.POST(prefix+route, func(c *gin.Context) {
				if route == "status" {
					if _, ok := c.Get(updateWriterKey); ok {
						t.Fatal("ordinary request captured")
					}
				} else {
					restore := updateDeadline(c)
					restore()
				}
				c.String(http.StatusOK, "ok")
			})
			url := strings.NewReplacer(":version", "v26.11.9", ":fileName", "geoip.dat").Replace(prefix + route)
			req := httptest.NewRequest(http.MethodPost, url, nil)
			req.Header.Set("Accept-Encoding", "gzip")
			w := &updateDeadlineRecorder{ResponseRecorder: httptest.NewRecorder()}
			router.ServeHTTP(w, req)
			want := 6*time.Minute - 30*time.Second
			if route == "installXray/:version" {
				want = 10*time.Minute - 30*time.Second
			}
			if route != "status" && (len(w.deadlines) != 2 || w.deadlines[0].Sub(w.deadlines[1]) < want-5*time.Second || w.deadlines[0].Sub(w.deadlines[1]) > want+5*time.Second) {
				t.Fatalf("download and reply deadlines were not set: %v", w.deadlines)
			}
		})
	}
}
