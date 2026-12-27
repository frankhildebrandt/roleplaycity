package access

import (
	"sync"
	"time"
)

// Each credential has a hard deadline and is forgotten even if traffic stops.
type cache[T any] struct {
	mu     sync.Mutex
	values map[string]*entry[T]
}

type entry[T any] struct {
	value T
	until time.Time
	timer *time.Timer
}

func (c *cache[T]) put(key string, value T, until time.Time) bool {
	c.mu.Lock()
	defer c.mu.Unlock()
	if len(c.values) >= 512 || c.values[key] != nil || !until.After(time.Now()) {
		return false
	}
	if c.values == nil {
		c.values = make(map[string]*entry[T])
	}
	e := &entry[T]{value: value, until: until}
	e.timer = time.AfterFunc(time.Until(until), func() {
		c.mu.Lock()
		defer c.mu.Unlock()
		if c.values[key] == e {
			delete(c.values, key)
		}
	})
	c.values[key] = e
	return true
}

func (c *cache[T]) get(key string, consume bool) (T, bool) {
	c.mu.Lock()
	defer c.mu.Unlock()
	e := c.values[key]
	if e == nil || !time.Now().Before(e.until) {
		var zero T
		return zero, false
	}
	if consume {
		delete(c.values, key)
		e.timer.Stop()
	}
	return e.value, true
}
