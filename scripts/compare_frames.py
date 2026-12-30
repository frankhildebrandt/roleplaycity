"""Time several checkouts of the engine at once. They take turns of half a second, because a changing clock rate or other
programs on the GPU easily shift separate runs by more than the difference in question.

python3 scripts/compare_frames.py stadt . ../before"""

import argparse
import os
import re
import signal
import subprocess
from pathlib import Path


def start(checkout, args):
    env = dict(os.environ, RPC_VARIANTS=args.effects, RPC_ROUNDS=str(args.rounds))
    command = ["./build/roleplaycity", "check3d", "effekte", "gross", str(args.level), args.scene]
    run = subprocess.Popen(command, cwd=checkout, env=env, stdout=subprocess.PIPE, text=True)
    run.send_signal(signal.SIGSTOP)
    return run


def take_turns(runs, seconds=0.5):
    while waiting := [run for run in runs if run.poll() is None]:
        for run in waiting:
            run.send_signal(signal.SIGCONT)
            try:
                run.wait(seconds)
            except subprocess.TimeoutExpired:
                run.send_signal(signal.SIGSTOP)


def times(run):
    found = re.search(r"^effekte scene=\S+ (.*)", run.stdout.read(), re.MULTILINE)
    return found[1] if found else f"failed ({run.returncode})"


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("scene", help="a name from tests/render_scenes.lua")
    parser.add_argument("checkouts", nargs="+", type=Path, help="folders with a finished build of their own")
    parser.add_argument("--level", type=int, default=3, help="graphics level 1 to 3 (default: 3)")
    parser.add_argument("--effects", default="alles", help="variants of tests/film_timing.lua (default: alles)")
    parser.add_argument("--rounds", type=int, default=5)
    args = parser.parse_args()
    runs = [start(checkout, args) for checkout in args.checkouts]
    try:
        take_turns(runs)
    finally:
        for run in runs:
            run.kill()
    for checkout, run in zip(args.checkouts, runs):
        print(f"{args.scene} {checkout}: {times(run)}")


if __name__ == "__main__":
    main()
