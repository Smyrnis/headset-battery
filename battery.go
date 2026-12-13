// Reading the level from the headset over its wireless receiver.

package main

import (
	"fmt"
	"os"
	"path/filepath"
	"strings"
	"syscall"
	"time"
)

const (
	receiver = "HID_ID=0003:00001B1C:00000A64"
	level    = 0x0f
	status   = 0x10
)

type battery struct {
	present  bool // false: receiver unplugged or headset off
	percent  int
	charging bool
}

// String is what the widget parses.
func (b battery) String() string {
	if !b.present {
		return "off"
	}
	charging := 0
	if b.charging {
		charging = 1
	}
	return fmt.Sprintf("%d %d", b.percent, charging)
}

// parse returns the value of a successful "get property" reply from the headset.
// Other programs' replies reach us too (OpenRGB), so anything else is ignored.
func parse(r []byte) (int, bool) {
	if len(r) < 6 || r[1] != 0x01 || r[2] != 0x02 || r[3] != 0x00 {
		return 0, false
	}
	return int(r[4]) | int(r[5])<<8, true
}

func get(dev *os.File, property byte) (int, bool) {
	reply := make([]byte, 64)

	// Drop stale replies.
	if dev.SetReadDeadline(time.Now().Add(5*time.Millisecond)) != nil {
		return 0, false
	}
	for {
		if _, err := dev.Read(reply); err != nil {
			break
		}
	}

	request := make([]byte, 64)
	copy(request, []byte{0x02, 0x09, 0x02, property})
	if _, err := dev.Write(request); err != nil {
		return 0, false
	}

	dev.SetReadDeadline(time.Now().Add(time.Second))
	for {
		n, err := dev.Read(reply)
		if err != nil {
			return 0, false
		}
		if value, ok := parse(reply[:n]); ok {
			return value, true
		}
	}
}

func readBattery() battery {
	// The receiver has several hidraw nodes; only one of them answers.
	nodes, _ := filepath.Glob("/sys/class/hidraw/*")
	for _, node := range nodes {
		uevent, err := os.ReadFile(node + "/device/uevent")
		if err != nil || !strings.Contains(string(uevent), receiver) {
			continue
		}
		dev, err := os.OpenFile("/dev/"+filepath.Base(node), os.O_RDWR|syscall.O_NONBLOCK, 0)
		if err != nil {
			continue
		}
		defer dev.Close()
		tenths, ok := get(dev, level)
		if !ok || tenths > 1000 {
			continue
		}
		charge, ok := get(dev, status)
		return battery{true, (tenths + 5) / 10, ok && charge == 1}
	}
	return battery{}
}
