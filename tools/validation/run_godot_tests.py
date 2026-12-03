#!/usr/bin/env python3
"""Run Godot checks with a separate project, cache and user profile folder."""

import argparse
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import uuid


ROOT = Path(__file__).resolve().parents[2]
DEFAULT_SUITES = ["test_runner", "ui_smoke"]
ENGINE_ERROR = re.compile(r"^(?:SCRIPT ERROR|ERROR):", re.MULTILINE)


def run_godot(godot, project, arguments, env, timeout):
    command = [godot, "--path", str(project), *arguments]
    print(f"\nGodot: {' '.join(arguments)}", flush=True)
    result = subprocess.run(
        command, env=env, text=True, stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT, errors="replace", timeout=timeout,
    )
    print(result.stdout, end="", flush=True)
    if result.returncode or ENGINE_ERROR.search(result.stdout):
        raise RuntimeError(f"Godot failed while running {' '.join(arguments)}")


def run_suites(godot, suites, screenshots, resolution):
    with tempfile.TemporaryDirectory(prefix="elephantcoding-tests-") as directory:
        temporary = Path(directory)
        project = temporary / "godot"
        shutil.copytree(
            ROOT / "godot", project,
            ignore=shutil.ignore_patterns(
                ".godot", ".import", ".DS_Store", "._*", "android", "ios"
            ),
        )
        # macOS does not honour XDG_DATA_HOME. Use a unique custom directory on
        # every platform and verify it again before any UI test can run.
        sandbox = f"ElephantCoding-Test-{uuid.uuid4().hex}"
        config = project / "project.godot"
        text = config.read_text(encoding="utf-8")
        if "[application]\n" not in text or "config/custom_user_dir_name" in text:
            raise RuntimeError("Unexpected project profile settings")
        env = os.environ.copy()
        env["XDG_DATA_HOME"] = str(temporary / "user-data")

        def select_profile(name):
            profile = f"{sandbox}-{name}"
            settings = text.replace(
                "[application]\n",
                f'[application]\n\nconfig/use_custom_user_dir=true\n'
                f'config/custom_user_dir_name="{profile}"\n',
                1,
            )
            config.write_text(settings, encoding="utf-8")
            env["ELEPHANTCODING_TEST_PROFILE"] = profile

        select_profile("import")
        run_godot(godot, project, ["--headless", "--no-header", "--editor", "--import"], env, 120)
        if screenshots:
            select_profile("screenshots")
            run_godot(
                godot, project, [
                    "--resolution", resolution, "--script", "res://tests/screenshots.gd",
                    "--", str(screenshots.resolve()),
                ], env, 120,
            )
        else:
            for suite in suites:
                select_profile(suite)
                run_godot(
                    godot, project, ["--headless", "--script", f"res://tests/{suite}.gd"],
                    env, 90,
                )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default=os.environ.get("GODOT_BIN", "godot"))
    parser.add_argument("--screenshots", type=Path, help="Render captures to this directory")
    parser.add_argument("--resolution", default="1280x720", help="Size for rendered captures")
    parser.add_argument("suites", nargs="*", help="Test script names without .gd")
    args = parser.parse_args()
    godot = shutil.which(args.godot)
    if not godot:
        parser.error(f"Godot editor binary not found: {args.godot}")
    extra = sorted(path.stem for path in (ROOT / "godot" / "tests").glob("*_test.gd"))
    available = DEFAULT_SUITES + extra
    unknown = set(args.suites) - set(available)
    if unknown:
        parser.error(f"Unknown test suite: {', '.join(sorted(unknown))}")
    if args.screenshots and args.suites:
        parser.error("--screenshots cannot be combined with test suites")
    try:
        run_suites(godot, args.suites or available, args.screenshots, args.resolution)
    except (OSError, RuntimeError, subprocess.TimeoutExpired) as error:
        print(error, file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
