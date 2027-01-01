package update

import (
	"context"
	"io"
	"net/http"
	"time"
)

// steady ends a request that makes no progress. A slow line may take as long as it needs.
type steady struct {
	io.ReadCloser
	ctx    context.Context
	cancel context.CancelCauseFunc
	timer  *time.Timer
	stall  time.Duration
}

func (s *source) send(req *http.Request) (*http.Response, error) {
	body := &steady{stall: s.stall}
	body.ctx, body.cancel = context.WithCancelCause(req.Context())
	body.timer = time.AfterFunc(s.stall, func() { body.cancel(context.DeadlineExceeded) })
	resp, err := s.client.Do(req.WithContext(body.ctx))
	if err != nil {
		err = body.reason(err)
		body.release()
		return nil, err
	}
	body.ReadCloser, resp.Body = resp.Body, body
	return resp, nil
}

func (b *steady) Read(p []byte) (int, error) {
	n, err := b.ReadCloser.Read(p)
	if n > 0 {
		b.timer.Reset(b.stall)
	}
	if err != nil && err != io.EOF {
		err = b.reason(err)
	}
	return n, err
}

func (b *steady) Close() error {
	b.release()
	return b.ReadCloser.Close()
}

func (b *steady) release() {
	b.timer.Stop()
	b.cancel(nil)
}

func (b *steady) reason(err error) error {
	if cause := context.Cause(b.ctx); cause != nil {
		return cause
	}
	return err
}
