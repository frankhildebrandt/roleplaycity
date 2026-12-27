package access

import (
	"net/http"
	"net/netip"
	"strings"
	"sync/atomic"
	"time"
)

// Bound the number of unconfirmed logins a single source can keep in memory.
// Only the local reverse proxy may supply the last forwarded address.
type startLimit struct{ cache[*atomic.Uint32] }

func (s *startLimit) allow(r *http.Request) bool {
	peer, err := netip.ParseAddrPort(r.RemoteAddr)
	if err != nil {
		return false
	}
	addr := peer.Addr().Unmap()
	if chain := r.Header.Values("X-Forwarded-For"); addr.IsLoopback() && len(chain) > 0 {
		last := chain[len(chain)-1]
		if ip, err := netip.ParseAddr(strings.TrimSpace(last[strings.LastIndexByte(last, ',')+1:])); err == nil {
			addr = ip.Unmap()
		}
	}
	if addr.Is6() {
		addr = netip.PrefixFrom(addr, 64).Masked().Addr()
	}
	key := addr.String()
	count, ok := s.get(key, false)
	if !ok {
		s.put(key, new(atomic.Uint32), time.Now().Add(time.Minute))
		count, ok = s.get(key, false)
	}
	return ok && count.Add(1) <= 20
}
