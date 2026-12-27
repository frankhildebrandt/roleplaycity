package release

import (
	"encoding/json"
	"testing"
	"time"
)

func TestCalendarVersion(t *testing.T) {
	zone, err := time.LoadLocation("Europe/Berlin")
	if err != nil {
		t.Fatal(err)
	}
	previous := &Info{Build: Build{Sequence: 5000001}}
	for _, test := range []struct{ utc, want string }{
		{"2026-12-31T22:59:59Z", "2026.12.3"},
		{"2026-12-31T23:00:00Z", "2027.01.1"},
		{"2027-01-11T00:00:00Z", "2027.01.2"},
		{"2027-05-31T22:00:00Z", "2027.06.1"},
	} {
		now, err := time.Parse(time.RFC3339, test.utc)
		if err != nil {
			t.Fatal(err)
		}
		got, err := NextVersion(previous, now.In(zone))
		if err != nil || got.String() != test.want {
			t.Fatal(test, got, err)
		}
		encoded, err := json.Marshal(got)
		if err != nil || string(encoded) != "\""+test.want+"\"" {
			t.Fatal(err, string(encoded))
		}
		if json.Unmarshal(encoded, &previous.Version) != nil || previous.Version != got {
			t.Fatal("version did not round-trip")
		}
	}
	if _, err := NextVersion(previous, time.Date(2026, 1, 1, 0, 0, 0, 0, zone)); err == nil {
		t.Fatal("clock regression accepted")
	}
	if (Version{2027, 1, 10}).Compare(Version{2027, 1, 9}) <= 0 {
		t.Fatal("wrong numeric order")
	}
	var old Build
	if err := json.Unmarshal([]byte(`{"sequence":4000001}`), &old); err != nil || old.PublicVersion().String() != "2026.12.1" {
		t.Fatal(old, err)
	}
	for _, invalid := range []string{"", "2026.1.1", "2026.12.01", "2026.13.1", "2026.00.1", "2026.01.0", "2026.12.1x", "2026.02.-1"} {
		if new(Version).UnmarshalText([]byte(invalid)) == nil {
			t.Fatal(invalid)
		}
	}
}
