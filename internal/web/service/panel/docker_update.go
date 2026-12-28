package panel

import (
	"bufio"
	"context"
	"fmt"
	"io"
	"net"
	"os"
	"strconv"
	"strings"
	"time"

	"github.com/Mr-huzhifei/Huzfvpn/v3/internal/config"
)

const (
	dockerUpdateDirectory = "/run/huzf-updater"
	dockerUpdateSocket    = dockerUpdateDirectory + "/control.sock"
)

func inDocker() bool {
	return strings.EqualFold(config.Getenv("XUI_IN_DOCKER"), "true")
}

func dockerUpdaterAvailable(path string) bool {
	info, err := os.Stat(path)
	return err == nil && info.Mode()&os.ModeSocket != 0
}

func requestDockerUpdate(path, tag string) (int64, error) {
	request := "update"
	if tag != "" {
		if !stableTagRegex.MatchString(tag) || strings.HasPrefix(tag, "v") {
			return 0, fmt.Errorf("invalid Docker image version")
		}
		request += " " + tag
	}
	dialer := net.Dialer{Timeout: 2 * time.Second}
	connection, err := dialer.DialContext(context.Background(), "unix", path)
	if err != nil {
		return 0, fmt.Errorf("Docker host updater unavailable; check huzf-compose-update.socket (Compose) or huzf-update.socket (Baota) on the host")
	}
	defer connection.Close()
	if err := connection.SetDeadline(time.Now().Add(5 * time.Second)); err != nil {
		return 0, err
	}
	if _, err := io.WriteString(connection, request+"\n"); err != nil {
		return 0, fmt.Errorf("Docker host updater request failed: %w", err)
	}
	reply, err := bufio.NewReader(io.LimitReader(connection, 32)).ReadString('\n')
	if err != nil {
		return 0, fmt.Errorf("Docker host updater did not acknowledge the request: %w", err)
	}
	if reply == "busy\n" {
		return 0, fmt.Errorf("Docker update already in progress or recently requested")
	}
	if tag != "" && reply == "invalid\n" {
		return 0, fmt.Errorf("upgrade the Docker host updater using the current install-docker-baota.sh with --compose or --enable-panel-update before selecting a version")
	}
	runID, err := strconv.ParseInt(strings.TrimSuffix(reply, "\n"), 10, 64)
	if err != nil || runID <= 0 || reply != strconv.FormatInt(runID, 10)+"\n" {
		return 0, fmt.Errorf("Docker host updater rejected the request; check the host service logs")
	}
	return runID, nil
}
