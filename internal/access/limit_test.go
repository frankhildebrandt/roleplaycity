package access

import (
	"net/http/httptest"
	"testing"
)

func TestStartBudget(t *testing.T) {
	var starts startLimit
	r := httptest.NewRequest("GET", startPath, nil)
	r.RemoteAddr = "127.0.0.1:8080"
	r.Header.Set("X-Forwarded-For", "192.0.2.1, 2001:db8::1")
	for range 20 {
		if !starts.allow(r) {
			t.Fatal("normal start rejected")
		}
	}
	r.Header.Set("X-Forwarded-For", "2001:db8::2")
	if starts.allow(r) {
		t.Fatal("same IPv6 network has unlimited starts")
	}
	r.Header.Set("X-Forwarded-For", "192.0.2.3")
	if !starts.allow(r) {
		t.Fatal("different client blocked")
	}
	r.RemoteAddr = "192.0.2.3:8080"
	r.Header.Set("X-Forwarded-For", "192.0.2.4")
	for range 19 {
		if !starts.allow(r) {
			t.Fatal("untrusted proxy consumed too much budget")
		}
	}
	if starts.allow(r) {
		t.Fatal("external client chose its own proxy address")
	}
}
