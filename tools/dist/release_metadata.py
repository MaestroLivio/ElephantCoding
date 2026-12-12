#!/usr/bin/env python3
"""Verify distribution inputs, inventory selected binary payloads, and hash outputs."""

import argparse
import hashlib
import json
import platform
import re
import shutil
import subprocess
import sys
import urllib.request
import zipfile
from pathlib import Path

DIST_TOOLS = Path(__file__).resolve().parent
GODOT = json.loads((DIST_TOOLS / "toolchain.json").read_text())["godot"]
WEB_FILES = (
    "index.html", "index.js", "index.wasm", "index.pck", "index.audio.worklet.js",
    "index.audio.position.worklet.js", "index.png", "index.icon.png",
    "index.apple-touch-icon.png",
    "index.144x144.png", "index.180x180.png", "index.512x512.png",
    "index.manifest.json", "index.offline.html", "index.service.worker.js",
)
BASE_NOTICES = {
    "LICENSE": "LICENSE",
    "THIRD_PARTY_NOTICES.md": "THIRD_PARTY_NOTICES.md",
    "README.md": "README.md",
    "docs/ATTRIBUTION.md": "ATTRIBUTION.md",
    "docs/TEACHER_GUIDE.md": "TEACHER_GUIDE.md",
    "docs/SCHEDE_STAMPABILI.md": "SCHEDE_STAMPABILI.md",
}
SUFFIXES = {
    "Linux": ("Linux-x86_64.tar.gz", "Linux-x86_64.deb"),
    "macOS": ("macOS-universal.zip", "macOS-universal.dmg"),
    "Windows": ("Windows-x86_64-portable.zip", "Windows-x86_64-Setup.exe"),
    "Web": ("Web.zip",),
    "Android": ("Android-arm64-debug.apk",),
}


def sha(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def require_hash(path, expected):
    actual = sha(path)
    if actual != expected:
        raise ValueError(f"{path.name}: expected SHA-256 {expected}, found {actual}")
    return actual


def command(*args):
    return subprocess.check_output(args, text=True, stderr=subprocess.STDOUT).strip()


def write_json(path, content):
    path.write_text(json.dumps(content, ensure_ascii=False, indent=2, sort_keys=True) + "\n")


def verify_version(project):
    def field(text, key):
        hits = re.findall(rf"^{re.escape(key)}=\"([^\"]+)\"$", text, re.M)
        if len(hits) != 1:
            raise ValueError(f"expected exactly one {key}")
        return hits[0]

    version = field((project / "project.godot").read_text(), "config/version")
    if not re.fullmatch(r"(?:0|[1-9]\d*)\.(?:0|[1-9]\d*)\.(?:0|[1-9]\d*)", version, re.ASCII):
        raise ValueError(f"expected numeric MAJOR.MINOR.PATCH, found {version!r}")
    if max(map(int, version.split("."))) > 65535:
        raise ValueError("version components must fit in Windows four-part version fields")
    presets = (project / "export_presets.cfg").read_text()
    for key in ("application/short_version", "application/version", "version/name"):
        if field(presets, key) != version:
            raise ValueError(f"{key} must match project version {version}")
    for key in ("application/file_version", "application/product_version"):
        if field(presets, key) != version + ".0":
            raise ValueError(f"{key} must match project version {version}.0")
    return version


def stage_notices(source, notice_dir, cache):
    notice_dir.mkdir()
    for name, target in BASE_NOTICES.items():
        shutil.copyfile(source / name, notice_dir / target)
    for name, expected in GODOT["notices"].items():
        target = notice_dir / f"Godot-{name}"
        if cache:
            shutil.copyfile(cache / name, target)
        else:
            url = f'https://raw.githubusercontent.com/godotengine/godot/{GODOT["commit"]}/{name}'
            with urllib.request.urlopen(url, timeout=30) as reply:
                # Both official texts are well below this bound.
                target.write_bytes(reply.read(1_000_000))
        require_hash(target, expected)


def prepare(args):
    source = args.source
    version = verify_version(source / "godot")
    godot_version = command(args.editor, "--version")
    if godot_version != GODOT["version"]:
        raise ValueError(f'expected Godot {GODOT["version"]}, found {godot_version}')
    stage_notices(source, args.notices, args.notice_cache)
    templates = {}
    for target in args.targets:
        filename, digest = GODOT["templates"][target]
        templates[target] = {"filename": filename, "sha256": require_hash(args.templates / filename, digest)}
    manifest = {
        "schema": 1,
        "project": "ElephantCoding",
        "version": version,
        "source": {"commit": args.commit, "tree": args.tree, "tag": args.tag or None, "epoch": args.epoch},
        "host": {"os": platform.system(), "release": platform.release(), "architecture": platform.machine()},
        "toolchain": {
            "godot": {"version": godot_version, "upstream_commit": GODOT["commit"], "editor_sha256": sha(Path(args.editor))},
            "templates": templates,
            "python": platform.python_version(),
            "git": command("git", "--version"),
            "zip": zipfile.zlib.ZLIB_RUNTIME_VERSION,
        },
        "inputs": {
            "project.godot": sha(source / "godot/project.godot"),
            "export_presets.cfg": sha(source / "godot/export_presets.cfg"),
            "toolchain.json": sha(DIST_TOOLS / "toolchain.json"),
        },
        "notices": {
            "godot_source": f"https://github.com/godotengine/godot/tree/{GODOT['commit']}",
            "scope": "Upstream runtime and font notices are conservative, not a feature-level SBOM.",
            "files": {p.name: sha(p) for p in sorted(args.notices.iterdir())},
        },
        "targets": args.targets,
    }
    write_json(args.notices / "BUILD_SOURCE.json", manifest)
    project_notices = source / "godot/licenses"
    if project_notices.exists():
        raise ValueError("godot/licenses is reserved for generated release notices")
    shutil.copytree(args.notices, project_notices)
    presets = source / "godot/export_presets.cfg"
    data = presets.read_text()
    data, count = re.subn(r'^include_filter="([^"]*)"$', r'include_filter="\1,licenses/*"', data, flags=re.M)
    if count != len(SUFFIXES):
        raise ValueError("expected an include filter in each export preset")
    presets.write_text(data)
    manifest["inputs"]["effective_export_presets.cfg"] = sha(presets)
    write_json(args.manifest, manifest)


def zip_web(export, notices, output):
    with zipfile.ZipFile(output, "w", compression=zipfile.ZIP_DEFLATED) as archive:
        for name in WEB_FILES:
            path = export / name
            if not path.is_file() or not path.stat().st_size:
                raise ValueError(f"missing or empty Web output: {name}")
            if name == "index.service.worker.js":
                # The stock worker fills the PCK/WASM cache on the second load.
                # Finish the whole cache during install so a first visit suffices.
                worker = path.read_text()
                preload = "cache.addAll(CACHED_FILES)"
                if worker.count(preload) != 1:
                    raise ValueError("unexpected Godot PWA cache installation code")
                worker = worker.replace(preload, f"cache.addAll({json.dumps([f for f in WEB_FILES if f != name])})")
                lookup = "let cached = await cache.match(event.request);"
                if worker.count(lookup) != 1:
                    raise ValueError("unexpected Godot PWA cache lookup")
                # The public directory URL and its index are the same entry point.
                # Leave other paths alone so a missing page can still return 404.
                worker = worker.replace(lookup, lookup + """
\t\t\t\tif (cached == null && isNavigate && url === self.registration.scope) {
\t\t\t\t\tcached = await cache.match('index.html');
\t\t\t\t}""")
                archive.writestr(name, worker)
            else:
                archive.write(path, name)
        for path in sorted(notices.iterdir()):
            archive.write(path, f"licenses/{path.name}")


def inspect_zip(path, prefix, notice_dir):
    with zipfile.ZipFile(path) as archive:
        bad = archive.testzip()
        if bad:
            raise ValueError(f"{path.name}: bad zip member {bad}")
        for notice in sorted(notice_dir.iterdir()):
            if archive.read(prefix + notice.name) != notice.read_bytes():
                raise ValueError(f"{path.name}: notice content differs: {notice.name}")


def describe_nsis(args):
    compiler = Path(shutil.which(args.compiler) or args.compiler)
    version = command(str(compiler), "-VERSION")
    header = command(str(compiler), "-HDRINFO")
    packed = re.search(r"\bNSIS_PACKEDVERSION=0x([0-9a-f]+)", header, re.I)
    if not packed or int(packed[1], 16) >> 24 != 3:
        raise ValueError(f"expected NSIS 3, found {version}")
    notice = args.output / "NSIS-COPYING.txt"
    if not args.copying.is_file() or not args.copying.stat().st_size:
        raise ValueError("provide official NSIS COPYING with EC_NSIS_COPYING")
    shutil.copyfile(args.copying, notice)
    write_json(args.report, {
        "signature": "Authenticode" if args.signed else "unsigned",
        "nsis": {"version": version, "packed_version": packed[1], "compiler_sha256": sha(compiler),
                 "notices_sha256": sha(notice)},
        "checks": ["portable ZIP and notices", "NSIS compiler produced the installer"],
        "pending": ["installer payload extraction and hash comparison", "native install, upgrade, launch and uninstall"],
    })


def describe_apk(args):
    with zipfile.ZipFile(args.apk) as archive:
        native_abis = {name.split("/")[1] for name in archive.namelist()
                       if name.startswith("lib/") and name.endswith(".so")}
        if native_abis != {"arm64-v8a"}:
            raise ValueError(f"expected Android arm64-v8a only, found {sorted(native_abis)}")
    package_info = command(args.aapt, "dump", "badging", str(args.apk))
    expected = rf"^package: name='org\.elephantcoding\.nilo'.*versionName='{re.escape(args.version)}'"
    if not re.search(expected, package_info, re.M):
        raise ValueError("wrong Android package or version")
    certificate = re.findall(r"^Signer #[0-9]+ certificate SHA-256 digest: ([0-9a-f]+)$",
                             args.cert.read_text(), re.M | re.I)
    if len(certificate) != 1:
        raise ValueError("expected exactly one APK signing certificate")
    write_json(args.report, {
        "signature": "debug",
        "android": {"certificate_sha256": certificate[0], "abi": sorted(native_abis),
                    "apksigner": command(args.signer, "version")},
        "checks": ["APK ZIP notices", "package name, version and ABI", "apksigner verification"],
        "pending": ["native install, upgrade and launch"],
    })


def finish(args):
    manifest = json.loads(args.manifest.read_text())
    prefix = f"ElephantCoding-{manifest['version']}-"
    names = {prefix + suffix: target for target in manifest["targets"] for suffix in SUFFIXES[target]}
    if set(names) != {p.name for p in args.output.iterdir()}:
        raise ValueError("output directory does not match the selected artifact list")
    for target in manifest["targets"]:
        report = json.loads((args.reports / f"{target}.json").read_text())
        manifest.setdefault("verification", {})[target] = report
    manifest["artifacts"] = [
        {"name": name, "target": target, "bytes": (args.output / name).stat().st_size,
         "sha256": sha(args.output / name)}
        for name, target in sorted(names.items())
    ]
    output_manifest = args.output / "build-provenance.json"
    write_json(output_manifest, manifest)
    lines = [f"{item['sha256']}  {item['name']}" for item in manifest["artifacts"]]
    lines.append(f"{sha(output_manifest)}  {output_manifest.name}")
    (args.output / "SHA256SUMS.txt").write_text("\n".join(lines) + "\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="action", required=True)
    pre = sub.add_parser("prepare")
    for flag in ("source", "notices", "templates", "manifest"):
        pre.add_argument(f"--{flag}", type=Path, required=True)
    pre.add_argument("--notice-cache", type=Path)
    for flag in ("commit", "tree", "editor", "tag"):
        pre.add_argument(f"--{flag}", required=True)
    pre.add_argument("--epoch", type=int, required=True)
    pre.add_argument("targets", nargs="+", choices=list(SUFFIXES))
    final = sub.add_parser("finish")
    for flag in ("manifest", "output", "reports"):
        final.add_argument(f"--{flag}", type=Path, required=True)
    web = sub.add_parser("zip-web")
    for flag in ("export", "notices", "output"):
        web.add_argument(f"--{flag}", type=Path, required=True)
    inspect = sub.add_parser("inspect-zip")
    inspect.add_argument("zip", type=Path)
    inspect.add_argument("prefix")
    inspect.add_argument("notices", type=Path)
    versions = sub.add_parser("version")
    versions.add_argument("project", type=Path)
    check = sub.add_parser("check-release-archive")
    check.add_argument("archive", type=Path)
    nsis = sub.add_parser("nsis")
    nsis.add_argument("--compiler", required=True)
    for flag in ("output", "report", "copying"):
        nsis.add_argument(f"--{flag}", type=Path, required=True)
    nsis.add_argument("--signed", action="store_true")
    apk = sub.add_parser("apk")
    for flag in ("apk", "cert", "report"):
        apk.add_argument(f"--{flag}", type=Path, required=True)
    for flag in ("aapt", "signer", "version"):
        apk.add_argument(f"--{flag}", required=True)
    publish = sub.add_parser("publish")
    publish.add_argument("--source", type=Path, required=True)
    publish.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    if args.action == "prepare":
        prepare(args)
    elif args.action == "finish":
        finish(args)
    elif args.action == "zip-web":
        zip_web(args.export, args.notices, args.output)
    elif args.action == "inspect-zip":
        inspect_zip(args.zip, args.prefix, args.notices)
    elif args.action == "check-release-archive":
        require_hash(args.archive, GODOT["release_assets"][args.archive.name])
    elif args.action == "nsis":
        describe_nsis(args)
    elif args.action == "apk":
        describe_apk(args)
    elif args.action == "publish":
        if args.output.exists() or args.output.is_symlink():
            raise ValueError(f"existing build left untouched: {args.output}")
        args.source.rename(args.output)
    else:
        print(verify_version(args.project))


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, KeyError, zipfile.BadZipFile, subprocess.CalledProcessError) as error:
        sys.exit(f"ERROR: {error}")
