package main

import "testing"

func TestParsesOnlyHeadsetGetReplies(t *testing.T) {
	if v, ok := parse([]byte{1, 1, 2, 0, 0x04, 0x01}); !ok || v != 260 {
		t.Fatalf("got %d %v", v, ok)
	}
	for name, reply := range map[string][]byte{
		"from the receiver": {1, 0, 2, 0, 4, 1},
		"write ack":         {1, 1, 6, 0, 0, 0},
		"error code":        {1, 1, 2, 5, 0, 0},
		"short":             {1, 1, 2},
	} {
		if _, ok := parse(reply); ok {
			t.Errorf("accepted %s", name)
		}
	}
}

func TestOutputForTheWidget(t *testing.T) {
	for want, b := range map[string]battery{
		"off":  {},
		"40 1": {present: true, percent: 40, charging: true},
		"7 0":  {present: true, percent: 7},
	} {
		if got := b.String(); got != want {
			t.Errorf("got %q, want %q", got, want)
		}
	}
}
