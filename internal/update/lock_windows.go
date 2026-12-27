package update

import (
	"os"
	"path/filepath"
	"syscall"
)

// A zero share mode keeps the file exclusive until the owning process closes the handle.
func tryLock(root *os.Root) (*os.File, error) {
	const sharingViolation = syscall.Errno(32)
	path := filepath.Join(root.Name(), ".rpc-lock")
	info, err := os.Lstat(path)
	if !os.IsNotExist(err) && (err != nil || !info.Mode().IsRegular()) {
		return nil, ErrCache
	}
	p, err := syscall.UTF16PtrFromString(path)
	if err != nil {
		return nil, err
	}
	h, err := syscall.CreateFile(p, syscall.GENERIC_READ|syscall.GENERIC_WRITE, 0, nil, syscall.OPEN_ALWAYS, syscall.FILE_FLAG_OPEN_REPARSE_POINT, 0)
	if err == sharingViolation {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}
	return os.NewFile(uintptr(h), path), nil
}
