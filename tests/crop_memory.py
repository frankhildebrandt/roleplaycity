"""Sample the macOS client before, during and after repeated visits by ten nearby players."""

import argparse
import ctypes
import os
from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory

from crop_pilot import BUILD, CLIENT, ROOT


class Usage(ctypes.Structure):
    """rusage_info_v0, as defined in sys/resource.h."""

    _fields_ = [("uuid", ctypes.c_ubyte * 16)] + [
        (name, ctypes.c_uint64) for name in (
            "user", "system", "idle", "interrupts", "pageins", "wired", "resident", "footprint", "start", "end"
        )
    ]


def measure(source, pairs):
    lib = ctypes.CDLL("/usr/lib/libproc.dylib", use_errno=True)
    stats = Usage()
    with TemporaryDirectory(dir=BUILD) as folder:
        run = Path(folder)
        client = run / CLIENT.name
        shutil.copy2(source / "build" / CLIENT.name, client)
        for item in ("engine", "games", "shaders", "packages", "assets", "tests"):
            (run / item).symlink_to((ROOT if item == "tests" else source) / item, target_is_directory=True)
        env = dict(os.environ, RPC_CROP_CACHE=str(run / "cache"))
        env.pop("RPC_CROP_PILOT", None)
        args = [client, "check3d", "loading", "memory", "varied", str(pairs), "sample"]
        with subprocess.Popen(args, cwd=run, env=env, stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True) as proc:
            samples = 0
            for line in proc.stdout:
                if line.startswith("memory "):
                    if lib.proc_pid_rusage(proc.pid, 0, ctypes.byref(stats)):
                        raise OSError(ctypes.get_errno(), "proc_pid_rusage")
                    print(line.strip(), f"rss_mib={stats.resident / 2**20:.1f} footprint_mib={stats.footprint / 2**20:.1f}")
                    print("continue", file=proc.stdin, flush=True)
                    samples += 1
                elif not line.startswith("arrival frame="):
                    print(line.strip())
            if proc.wait():
                raise subprocess.CalledProcessError(proc.returncode, args)
            assert samples == 1 + 4 * pairs


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, default=ROOT, help="Checkout with a matching Release build")
    parser.add_argument("--pairs", type=int, default=4)
    args = parser.parse_args()
    if args.pairs < 1:
        parser.error("Expected at least one pair of visits")
    measure(args.source.resolve(), args.pairs)
