package update

import (
	"context"
	"crypto/sha256"
	"encoding/hex"
	"errors"
	"io"
	"os"
	"path"
	"strings"
	"sync"
)

// Each worker handles every path sharing a digest so an identical blob is fetched just once.
func (s *source) stage(ctx context.Context, root *os.Root, m Manifest, local map[string]string) error {
	groups := make(map[string][]File)
	for _, f := range m.Files {
		if err := root.MkdirAll(path.Dir(stage+"/"+f.Path), 0700); err != nil {
			return cached(err)
		}
		if groups[f.SHA256] == nil && local[f.SHA256] == "" {
			s.total += f.Size
		}
		groups[f.SHA256] = append(groups[f.SHA256], f)
	}
	s.report(0)
	ctx, cancel := context.WithCancelCause(ctx)
	defer cancel(nil)
	jobs := make(chan []File, len(groups))
	for _, files := range groups {
		jobs <- files
	}
	close(jobs)
	var workers sync.WaitGroup
	for range min(6, len(groups)) {
		workers.Go(func() {
			for files := range jobs {
				src := local[files[0].SHA256]
				for _, file := range files {
					if ctx.Err() != nil {
						return
					}
					if err := s.materialize(ctx, root, file, src); err != nil {
						cancel(err)
						return
					}
					src = stage + "/" + file.Path
				}
			}
		})
	}
	workers.Wait()
	return context.Cause(ctx)
}

func (f File) executable() bool {
	return !strings.Contains(f.Path, "/") && (f.Path == "roleplaycity" || f.Path == "roleplaycity.exe" || strings.HasSuffix(f.Path, ".dylib"))
}

func (s *source) materialize(ctx context.Context, root *os.Root, file File, src string) error {
	mode := os.FileMode(0600)
	if file.executable() {
		mode = 0700
	}
	out, err := root.OpenFile(stage+"/"+file.Path, os.O_CREATE|os.O_EXCL|os.O_WRONLY, mode)
	if err != nil {
		return cached(err)
	}
	if src == "" {
		err = s.download(ctx, out, file)
	} else {
		var in *os.File
		if in, err = root.Open(src); err == nil {
			err = copyVerified(ctx, out, in, file)
			in.Close()
		}
	}
	if closed := out.Close(); err == nil {
		err = closed
	}
	var fileErr *os.PathError
	if errors.As(err, &fileErr) {
		return cached(err)
	}
	return err
}

type stream struct {
	ctx    context.Context
	source io.Reader
}

func (s stream) Read(p []byte) (int, error) {
	if err := s.ctx.Err(); err != nil {
		return 0, err
	}
	return s.source.Read(p)
}

// Limit before hashing or writing so an oversized response cannot fill the disk.
func copyVerified(ctx context.Context, dst io.Writer, src io.Reader, f File) error {
	digest := sha256.New()
	buf := make([]byte, min(64<<10, f.Size+1))
	in := io.LimitReader(stream{ctx, src}, f.Size+1)
	n, err := io.CopyBuffer(io.MultiWriter(dst, digest), in, buf)
	if err != nil && err != io.ErrUnexpectedEOF {
		return err
	}
	if n != f.Size || hex.EncodeToString(digest.Sum(nil)) != f.SHA256 {
		return ErrIntegrity
	}
	return nil
}
