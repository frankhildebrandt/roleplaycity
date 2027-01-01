// Package fault carries the reason of a failed request to the launcher without its address or contents.
package fault

import "strconv"

// Status is an unexpected HTTP status.
type Status int

func (s Status) Error() string { return "HTTP " + strconv.Itoa(int(s)) }
