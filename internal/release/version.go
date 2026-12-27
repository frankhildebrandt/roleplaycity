package release

import (
	"cmp"
	"errors"
	"fmt"
	"time"
)

// Version is a calendar label. Signed update ordering still uses Build.Sequence.
type Version struct {
	Year, Month, Number int
}

func (v Version) String() string {
	return fmt.Sprintf("%04d.%02d.%d", v.Year, v.Month, v.Number)
}

func (v Version) Compare(other Version) int {
	return cmp.Or(cmp.Compare(v.Year, other.Year), cmp.Compare(v.Month, other.Month), cmp.Compare(v.Number, other.Number))
}

func (v Version) MarshalText() ([]byte, error) {
	return []byte(v.String()), nil
}

func (v *Version) UnmarshalText(text []byte) error {
	var parsed Version
	_, err := fmt.Sscanf(string(text), "%d.%d.%d", &parsed.Year, &parsed.Month, &parsed.Number)
	if err != nil || parsed.Year < 1000 || parsed.Year > 9999 || parsed.Month < 1 || parsed.Month > 12 ||
		parsed.Number < 1 || parsed.String() != string(text) {
		return errors.New("invalid calendar release")
	}
	*v = parsed
	return nil
}

// These were the only deployments before release.json carried a calendar label.
func (b Build) PublicVersion() Version {
	if b.Version == (Version{}) {
		switch b.Sequence {
		case 4000001:
			return Version{2026, 12, 1}
		case 5000001:
			return Version{2026, 12, 2}
		}
	}
	return b.Version
}

// Count from the active release only. Failed activations leave its number available.
func NextVersion(previous *Info, now time.Time) (Version, error) {
	next := Version{now.Year(), int(now.Month()), 1}
	if previous != nil {
		last := previous.PublicVersion()
		if last == (Version{}) || last.Year > next.Year || last.Year == next.Year && last.Month > next.Month {
			return Version{}, errors.New("previous release has no valid calendar predecessor")
		}
		if next.Year == last.Year && next.Month == last.Month {
			next.Number += last.Number
		}
	}
	return next, nil
}
