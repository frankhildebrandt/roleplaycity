package update

import (
	"context"
	"io"
	"net/http"
	"sync"
	"time"

	"github.com/frankhildebrandt/roleplaycity/internal/fault"
)

type source struct {
	client      http.Client
	base, token string
	progress    func(int64, int64)
	mu          sync.Mutex
	done, total int64
	stall       time.Duration
}

func newSource(o Options) *source {
	s := &source{base: o.BaseURL + "/update/", token: o.Token, progress: o.Progress, stall: time.Minute}
	if o.Client != nil {
		s.client = *o.Client
	}
	s.client.Jar = nil
	s.client.CheckRedirect = func(*http.Request, []*http.Request) error { return http.ErrUseLastResponse }
	s.client.Timeout = 0
	return s
}

func (s *source) get(ctx context.Context, path string) (*http.Response, error) {
	req, err := http.NewRequestWithContext(ctx, "GET", s.base+path, nil)
	if err != nil {
		return nil, err
	}
	req.Header.Set("Authorization", "Bearer "+s.token)
	req.Header.Set("Accept-Encoding", "identity")
	resp, err := s.send(req)
	if err != nil {
		return nil, err
	}
	switch resp.StatusCode {
	case http.StatusOK:
		return resp, nil
	case http.StatusUnauthorized, http.StatusForbidden:
		resp.Body.Close()
		return nil, ErrUnauthorized
	default:
		resp.Body.Close()
		return nil, fault.Status(resp.StatusCode)
	}
}

func (s *source) manifest(ctx context.Context, platform string) ([]byte, error) {
	resp, err := s.get(ctx, platform+"/manifest.json")
	if err != nil {
		return nil, err
	}
	defer resp.Body.Close()
	if resp.ContentLength > manifestLimit {
		return nil, ErrIntegrity
	}
	return io.ReadAll(io.LimitReader(resp.Body, manifestLimit+1))
}

func (s *source) download(ctx context.Context, out io.Writer, file File) error {
	resp, err := s.get(ctx, "blobs/"+file.SHA256)
	if err != nil {
		return err
	}
	defer resp.Body.Close()
	if resp.ContentLength >= 0 && resp.ContentLength != file.Size {
		return ErrIntegrity
	}
	return copyVerified(ctx, io.MultiWriter(out, s), resp.Body, file)
}

// Count bytes written by concurrent network workers, never local copies.
func (s *source) Write(data []byte) (int, error) {
	s.report(int64(len(data)))
	return len(data), nil
}

func (s *source) report(n int64) {
	if s.progress == nil {
		return
	}
	s.mu.Lock()
	defer s.mu.Unlock()
	s.done = min(s.total, s.done+n)
	s.progress(s.done, s.total)
}
