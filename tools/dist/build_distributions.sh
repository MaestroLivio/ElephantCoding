#!/usr/bin/env bash
# Build candidates from a clean Git checkout without publishing a release.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: tools/dist/build_distributions.sh [Linux] [macOS] [Windows] [Web] [Android]
Defaults: Linux, Windows and Web; additionally macOS on a Mac. Android is opt-in.
See docs/DISTRIBUTION.md for host dependencies, signing and verification.
EOF
}
say() { printf '\n==> %s\n' "$*"; }
fail() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
need() { command -v "$1" >/dev/null || fail "required tool not found: $1"; }
nonempty() { [[ -s "$1" ]] || fail "missing or empty output: $1"; }

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then usage; exit 0; fi
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
HOST="$(uname -s)"
if [[ "$#" == 0 ]]; then
  set -- Linux Windows Web
  if [[ "$HOST" == Darwin ]]; then set -- "$@" macOS; fi
fi
declare -a TARGETS=()
for target; do
  case "$target" in Linux|macOS|Windows|Web|Android) ;; *) usage; fail "unknown target: $target";; esac
  for existing in "${TARGETS[@]+"${TARGETS[@]}"}"; do
    [[ "$existing" != "$target" ]] || fail "duplicate target: $target"
  done
  TARGETS+=("$target")
done

need git
need python3
python3 -c 'import sys; sys.exit(sys.version_info < (3, 11))' || fail "Python 3.11+ required"
[[ -z "$(git -C "$ROOT" status --porcelain --untracked-files=normal)" ]] \
  || fail "build from a clean checkout (including untracked files); no output changed"
COMMIT="$(git -C "$ROOT" rev-parse --verify HEAD)"
TREE="$(git -C "$ROOT" rev-parse "$COMMIT^{tree}")"
EPOCH="$(git -C "$ROOT" show -s --format=%ct "$COMMIT")"
export SOURCE_DATE_EPOCH="$EPOCH"

WORK="$(mktemp -d "${TMPDIR:-/tmp}/elephantcoding-dist.XXXXXX")"
WORK="$(cd "$WORK" && pwd -P)"
PUBLISH_STAGE=
LOCK=
cleanup() {
  if [[ -n "$PUBLISH_STAGE" ]]; then rm -rf "$PUBLISH_STAGE"; fi
  if [[ -n "$LOCK" ]]; then rmdir "$LOCK"; fi
  rm -rf "$WORK"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
SOURCE="$WORK/source"
PROJECT="$SOURCE/godot"
OUT="$WORK/output"
RAW="$WORK/export"
NOTICES="$WORK/notices"
REPORTS="$WORK/reports"
MANIFEST="$WORK/metadata.json"
mkdir "$SOURCE" "$OUT" "$RAW" "$REPORTS"
git -C "$ROOT" archive "$COMMIT" | tar -xf - -C "$SOURCE"
TOOLS="$SOURCE/tools/dist"
META="$TOOLS/release_metadata.py"
VERSION="$(python3 "$META" version "$PROJECT")"
NAME="ElephantCoding"
BASE="$OUT/$NAME-$VERSION"
TAG=
if [[ "$(git -C "$ROOT" rev-parse --verify "refs/tags/v$VERSION^{commit}" 2>/dev/null || true)" == "$COMMIT" ]]; then
  TAG="v$VERSION"
fi
if [[ -n "${EC_RELEASE_TAG:-}" && "$EC_RELEASE_TAG" != "$TAG" ]]; then
  fail "expected tag $EC_RELEASE_TAG must be v$VERSION and resolve to HEAD $COMMIT"
fi

if [[ "$HOST" == Darwin ]]; then
  GODOT_DEFAULT=/Applications/Godot.app/Contents/MacOS/Godot
  TEMPLATE_DEFAULT="$HOME/Library/Application Support/Godot/export_templates/4.7.2.stable"
else
  GODOT_DEFAULT=godot
  TEMPLATE_DEFAULT="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/4.7.2.stable"
fi
need "${GODOT_BIN:-$GODOT_DEFAULT}"
GODOT="$(command -v "${GODOT_BIN:-$GODOT_DEFAULT}")"
TEMPLATES="${GODOT_TEMPLATE_DIR:-$TEMPLATE_DEFAULT}"
# Godot uses its installed template directory. Do not validate a directory it won't use.
[[ "$(cd "$TEMPLATES" && pwd -P)" == "$(cd "$TEMPLATE_DEFAULT" && pwd -P)" ]] \
  || fail "install templates at $TEMPLATE_DEFAULT (set XDG_DATA_HOME if appropriate)"
[[ "$(<"$TEMPLATES/version.txt")" == 4.7.2.stable ]] || fail "unexpected Godot template version.txt"

for target in "${TARGETS[@]}"; do
  case "$target" in
    macOS)
      [[ "$HOST" == Darwin ]] || fail "macOS packaging must run on macOS"
      for tool in hdiutil ditto codesign plutil; do need "$tool"; done
      if [[ -n "${EC_NOTARY_PROFILE:-}" || -n "${EC_MACOS_IDENTITY:-}" ]]; then
        [[ -n "${EC_NOTARY_PROFILE:-}" && -n "${EC_MACOS_IDENTITY:-}" ]] \
          || fail "provide both EC_MACOS_IDENTITY and EC_NOTARY_PROFILE, or neither"
        need xcrun
      fi
      ;;
    Windows)
      MAKENSIS_BIN="${MAKENSIS:-makensis}"
      need "$MAKENSIS_BIN"
      need zip
      [[ -f "${EC_NSIS_COPYING:-}" ]] || fail "set EC_NSIS_COPYING to the COPYING file for the installed NSIS version"
      if [[ -n "${EC_WINDOWS_PFX:-}" ]]; then need osslsigncode; fi
      ;;
    Android)
      APKSIGNER_BIN="${APKSIGNER:-apksigner}"
      AAPT_BIN="${AAPT:-aapt}"
      need "$APKSIGNER_BIN"
      need "$AAPT_BIN"
      ;;
  esac
done
notice_args=()
if [[ -n "${EC_GODOT_NOTICE_CACHE:-}" ]]; then notice_args=(--notice-cache "$EC_GODOT_NOTICE_CACHE"); fi
say "Verifying Godot editor, templates and upstream notices"
python3 "$META" prepare --source "$SOURCE" --notices "$NOTICES" \
  --templates "$TEMPLATES" --editor "$GODOT" --manifest "$MANIFEST" \
  --commit "$COMMIT" --tree "$TREE" --tag "$TAG" --epoch "$EPOCH" \
  ${notice_args[@]+"${notice_args[@]}"} "${TARGETS[@]}"

logged() {
  local log="$1"; shift
  if ! "$@" >"$log" 2>&1 || grep -qiE '^[[:space:]]*(SCRIPT )?ERROR:|Project export .* failed' "$log"; then
    tail -60 "$log" >&2
    fail "step failed: $(basename "$log" .log)"
  fi
}
check_package() {
  local log="$1"; shift
  logged "$log" "$@" --headless --quit-after 120 -- --elephantcoding-package-check
  grep -Fxq 'ELEPHANTCODING PACKAGE CHECK OK' "$log" || fail "package check did not reach the application"
}
say "Validating committed content and importing the isolated project"
python3 "$SOURCE/tools/validation/validate_content.py"
python3 "$SOURCE/tools/content/sync_data.py" --check
python3 "$SOURCE/tools/audio/build_voice_pack.py" --check
logged "$WORK/import.log" "$GODOT" --headless --path "$PROJECT" --editor --import

verify_zip() { python3 "$META" inspect-zip "$1" "$2" "$3"; }
signed_windows() {
  local path="$1"
  [[ -n "${EC_WINDOWS_PFX:-}" ]] || return 0
  # Keep the optional password out of command arguments and provenance.
  local passfile="$WORK/pfx-password"
  (umask 077; printf '%s\n' "${EC_WINDOWS_PASSWORD:-}" >"$passfile")
  osslsigncode sign -pkcs12 "$EC_WINDOWS_PFX" -readpass "$passfile" \
    -n "$NAME" -ts https://timestamp.digicert.com -in "$path" -out "$path.signed"
  rm -f "$passfile"
  osslsigncode verify -in "$path.signed"
  mv "$path.signed" "$path"
}

for target in "${TARGETS[@]}"; do
  export_dir="$RAW/$target"
  mkdir "$export_dir"
  case "$target" in
    Linux) export_name="$NAME.x86_64";;
    macOS) export_name="$NAME.zip";;
    Windows) export_name="$NAME.exe";;
    Web) export_name=index.html;;
    Android) export_name="$NAME.apk";;
  esac
  mode=--export-release
  if [[ "$target" == Android ]]; then mode=--export-debug; fi
  say "Exporting $target"
  logged "$WORK/export-$target.log" "$GODOT" --headless --path "$PROJECT" \
    "$mode" "$target" "$export_dir/$export_name"
  nonempty "$export_dir/$export_name"
  say "Packaging and inspecting $target"
  case "$target" in
    Linux)
      nonempty "$export_dir/$NAME.pck"
      portable="$WORK/linux/$NAME"
      deb="$WORK/deb"
      mkdir -p "$portable" "$deb"/{opt/elephantcoding,usr/bin,usr/share/applications,usr/share/doc/elephantcoding,usr/share/icons/hicolor/192x192/apps}
      install -m 0755 "$export_dir/$NAME.x86_64" "$portable/$NAME"
      cp "$export_dir/$NAME.pck" "$portable/"
      cp -R "$NOTICES" "$portable/licenses"
      install -m 0755 "$TOOLS/linux/install.sh" "$portable/"
      cp "$TOOLS/linux/elephantcoding.desktop" "$portable/"
      cp "$PROJECT/assets/icons/icon-192.png" "$portable/elephantcoding.png"
      tarball="$BASE-Linux-x86_64.tar.gz"
      tar -C "$WORK/linux" -czf "$tarball" "$NAME"
      mkdir "$WORK/linux-extract"
      tar -C "$WORK/linux-extract" -xzf "$tarball"
      diff -r "$NOTICES" "$WORK/linux-extract/$NAME/licenses"
      cp -p "$portable/$NAME" "$portable/$NAME.pck" "$deb/opt/elephantcoding/"
      cp "$portable/elephantcoding.desktop" "$deb/usr/share/applications/"
      cp "$portable/elephantcoding.png" "$deb/usr/share/icons/hicolor/192x192/apps/"
      cp "$NOTICES"/* "$deb/usr/share/doc/elephantcoding/"
      cp "$NOTICES/LICENSE" "$deb/usr/share/doc/elephantcoding/copyright"
      printf '#!/bin/sh\nexec /opt/elephantcoding/ElephantCoding "$@"\n' >"$deb/usr/bin/elephantcoding"
      chmod 0755 "$deb/usr/bin/elephantcoding"
      debfile="$BASE-Linux-x86_64.deb"
      python3 "$TOOLS/build_deb.py" --root "$deb" --out "$debfile" --version "$VERSION"
      python3 "$TOOLS/build_deb.py" --verify "$debfile" --notices "$NOTICES" --version "$VERSION"
      linux_run="pending native Linux x86_64 launch"
      if [[ "$HOST" == Linux && "$(uname -m)" == x86_64 ]]; then
        need dpkg-deb
        dpkg-deb -x "$debfile" "$WORK/deb-extract"
        PREFIX="$WORK/linux-user" "$WORK/linux-extract/$NAME/install.sh"
        diff -r "$NOTICES" "$WORK/linux-user/opt/elephantcoding/licenses"
        check_package "$WORK/linux-portable.log" "$WORK/linux-user/bin/elephantcoding"
        check_package "$WORK/linux-deb.log" "$WORK/deb-extract/opt/elephantcoding/$NAME"
        linux_run="portable installed to isolated prefix and launched headless; DEB extracted with dpkg-deb and launched headless"
      fi
      python3 -c 'import json,sys; print(json.dumps({"signature":"unsigned","checks":["tar extraction and notice comparison","DEB members, version and notices",sys.argv[1]],"pending":["system DEB install/upgrade/uninstall","interactive graphics/audio"]}))' "$linux_run" >"$REPORTS/$target.json"
      ;;
    macOS)
      mkdir "$WORK/mac"
      ditto -x -k "$export_dir/$NAME.zip" "$WORK/mac"
      app="$WORK/mac/$NAME.app"
      [[ "$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")" == "$VERSION" ]] || fail "wrong app version"
      [[ "$(plutil -extract CFBundleVersion raw "$app/Contents/Info.plist")" == "$VERSION" ]] || fail "wrong macOS build version"
      cp -R "$NOTICES" "$app/Contents/Resources/licenses"
      signed=ad-hoc
      dmg="$BASE-macOS-universal.dmg"
      dmgroot="$WORK/dmg"
      mkdir "$dmgroot"
      if [[ -n "${EC_MACOS_IDENTITY:-}" ]]; then
        codesign --force --options runtime --timestamp --sign "$EC_MACOS_IDENTITY" "$app"
        ditto -c -k --sequesterRsrc --keepParent "$app" "$WORK/notary.zip"
        xcrun notarytool submit "$WORK/notary.zip" --keychain-profile "$EC_NOTARY_PROFILE" --wait
        xcrun stapler staple "$app"
        xcrun stapler validate "$app"
        spctl -a -vvv -t exec "$app"
        signed=Developer-ID-notarized
        printf 'Build firmata e notarizzata. Trascina ElephantCoding in Applicazioni.\n' >"$dmgroot/LEGGIMI.txt"
      else
        codesign --force --sign - "$app"
        printf 'Build di test non notarizzata. Per la distribuzione usa una build firmata e notarizzata.\n' >"$dmgroot/LEGGIMI.txt"
      fi
      codesign --verify --deep --strict "$app"
      check_package "$WORK/macos-launch.log" "$app/Contents/MacOS/$NAME"
      maczip="$BASE-macOS-universal.zip"
      ditto -c -k --sequesterRsrc --keepParent "$app" "$maczip"
      verify_zip "$maczip" "$NAME.app/Contents/Resources/licenses/" "$NOTICES"
      ditto "$app" "$dmgroot/$NAME.app"
      ln -s /Applications "$dmgroot/Applications"
      hdiutil create -quiet -volname "$NAME" -srcfolder "$dmgroot" -format UDZO "$dmg"
      if [[ "$signed" == Developer-ID-notarized ]]; then
        codesign --force --timestamp --sign "$EC_MACOS_IDENTITY" "$dmg"
        xcrun notarytool submit "$dmg" --keychain-profile "$EC_NOTARY_PROFILE" --wait
        xcrun stapler staple "$dmg"
        xcrun stapler validate "$dmg"
        codesign --verify "$dmg"
      fi
      hdiutil verify "$dmg"
      mountpoint="$WORK/vol"
      mkdir "$mountpoint"
      hdiutil attach -quiet -nobrowse -readonly -mountpoint "$mountpoint" "$dmg"
      if ! diff -r "$NOTICES" "$mountpoint/$NAME.app/Contents/Resources/licenses"; then
        hdiutil detach -quiet "$mountpoint"
        fail "DMG notices differ"
      fi
      hdiutil detach -quiet "$mountpoint"
      python3 -c 'import json,sys; print(json.dumps({"signature":sys.argv[1],"dmg_signature":"unsigned" if sys.argv[1]=="ad-hoc" else sys.argv[1],"checks":["bundle version","strict codesign and native headless launch","ZIP and mounted DMG notices"],"pending":["GUI launch from downloaded package","second CPU architecture","interactive graphics/audio"]}))' "$signed" >"$REPORTS/$target.json"
      ;;
    Windows)
      nonempty "$export_dir/$NAME.pck"
      win="$WORK/windows/$NAME"
      mkdir -p "$win"
      cp "$export_dir/$NAME.exe" "$export_dir/$NAME.pck" "$win/"
      signed_windows "$win/$NAME.exe"
      cp -R "$NOTICES" "$win/licenses"
      winzip="$BASE-Windows-x86_64-portable.zip"
      (cd "$WORK/windows" && zip -q -X -r "$winzip" "$NAME")
      verify_zip "$winzip" "$NAME/licenses/" "$NOTICES"
      installer="$BASE-Windows-x86_64-Setup.exe"
      python3 "$META" nsis --compiler "$MAKENSIS_BIN" --output "$win/licenses" \
        --copying "$EC_NSIS_COPYING" --report "$REPORTS/$target.json" ${EC_WINDOWS_PFX:+--signed}
      "$MAKENSIS_BIN" -V2 "-DPRODUCT_VERSION=$VERSION" "-DSOURCE_DIR=$win" \
        "-DOUTPUT=$installer" "-DICON=$PROJECT/assets/icons/icon.ico" "$TOOLS/windows_installer.nsi" \
        || fail "makensis failed. For the macOS NSIS 3.13 Unicode issue, see docs/DISTRIBUTION.md"
      nonempty "$installer"
      signed_windows "$installer"
      ;;
    Web)
      webzip="$BASE-Web.zip"
      python3 "$META" zip-web --export "$export_dir" --notices "$NOTICES" --output "$webzip"
      verify_zip "$webzip" licenses/ "$NOTICES"
      printf '%s\n' '{"signature":"unsigned","checks":["explicit hosting file list including PWA manifest and worker","ZIP integrity and notices"],"pending":["first boot, offline reload and update in Chromium and other supported browsers","interactive graphics/audio"]}' >"$REPORTS/$target.json"
      ;;
    Android)
      apk="$BASE-Android-arm64-debug.apk"
      cp "$export_dir/$NAME.apk" "$apk"
      verify_zip "$apk" assets/licenses/ "$NOTICES"
      "$APKSIGNER_BIN" verify --verbose --print-certs "$apk" >"$WORK/apk-cert"
      python3 "$META" apk --apk "$apk" --cert "$WORK/apk-cert" \
        --signer "$APKSIGNER_BIN" --aapt "$AAPT_BIN" --version "$VERSION" --report "$REPORTS/$target.json"
      ;;
  esac
done

python3 "$META" finish --manifest "$MANIFEST" --output "$OUT" --reports "$REPORTS"
DIST="$ROOT/dist"
[[ ! -L "$DIST" ]] || fail "dist must not be a symbolic link"
mkdir -p "$DIST"
target_label="$(IFS=+; echo "${TARGETS[*]}")"
destination="$DIST/$NAME-$VERSION-${COMMIT:0:12}-$target_label"
new_lock="$destination.lock"
mkdir "$new_lock" || fail "another build holds $new_lock"
LOCK="$new_lock"
[[ ! -e "$destination" && ! -L "$destination" ]] || fail "existing build left untouched: $destination"
PUBLISH_STAGE="$(mktemp -d "$DIST/.stage.XXXXXX")"
cp "$OUT"/* "$PUBLISH_STAGE/"
python3 "$META" publish --source "$PUBLISH_STAGE" --output "$destination"
PUBLISH_STAGE=
say "Build candidate saved in $destination"
