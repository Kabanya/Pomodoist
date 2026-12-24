#!/usr/bin/env bash

set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
machine="$(uname -m)"
test_root="$(mktemp -d)"
trap 'rm -rf -- "$test_root"' EXIT

# shellcheck source=tool/linux/flavor.sh
source "$script_dir/flavor.sh"

# The identity table and the rendered identifiers are checked first; they need
# nothing but bash and sed.
"$script_dir/test_flavor_identity.sh"

bundle="$test_root/release bundle"
appdir="$test_root/Pomodoist AppDir"
plugin_search_root="$test_root/plugin root"
plugin_dir="$plugin_search_root/usr/lib/$machine-linux-gnu/gstreamer-1.0"
scanner_search_root="$test_root/scanner root"
scanner_dir="$scanner_search_root/usr/lib/$machine-linux-gnu/gstreamer1.0"
fake_bin="$test_root/fake bin"

mkdir -p -- "$bundle/data" "$bundle/lib" "$plugin_dir" "$scanner_dir" "$fake_bin"
printf '#!/usr/bin/env sh\n' > "$bundle/pomodoist"
printf 'printf "argument=%%s\\n" "$1"\n' >> "$bundle/pomodoist"
printf 'printf "appdir=%%s\\n" "$APPDIR"\n' >> "$bundle/pomodoist"
printf 'printf "ld-library-path=%%s\\n" "$LD_LIBRARY_PATH"\n' >> "$bundle/pomodoist"
printf 'printf "xdg-data-dirs=%%s\\n" "$XDG_DATA_DIRS"\n' >> "$bundle/pomodoist"
printf 'printf "gst-plugin-path=%%s\\n" "$GST_PLUGIN_SYSTEM_PATH_1_0"\n' >> "$bundle/pomodoist"
chmod 755 "$bundle/pomodoist"
printf 'asset\n' > "$bundle/data/example.txt"
extension_source="$bundle/data/gnome-extension/pomo@pomodoist.com"
mkdir -p -- "$extension_source"
printf '%s\n' '{"uuid":"pomo@pomodoist.com","name":"Pomo","version":1,"shell-version":["46","50","51"]}' > "$extension_source/metadata.json"
printf '%s\n' 'export default class Pomo {}' > "$extension_source/extension.js"
python3 "$script_dir/package_gnome_extension.py" --source "$extension_source" \
  --output "$bundle/data/gnome-extension/pomo@pomodoist.com.shell-extension.zip"
printf 'library\n' > "$bundle/lib/example.so"
printf 'layer-shell-runtime\n' > "$bundle/lib/libgtk-layer-shell.so.0.10.1"
ln -s libgtk-layer-shell.so.0.10.1 "$bundle/lib/libgtk-layer-shell.so.0"

mv "$bundle/data/gnome-extension/pomo@pomodoist.com.shell-extension.zip" "$test_root/extension.zip"
if POMODOIST_LINUX_BUNDLE="$bundle" POMODOIST_APPDIR="$test_root/incomplete AppDir" \
  "$script_dir/prepare_appdir.sh" > /dev/null 2>&1; then
  echo 'prepare_appdir.sh accepted a bundle without the offline GNOME helper' >&2
  exit 1
fi
test ! -e "$test_root/incomplete AppDir"
mv "$test_root/extension.zip" "$bundle/data/gnome-extension/pomo@pomodoist.com.shell-extension.zip"

# A non-production flavor takes its icon from web/icons/<flavor>/Icon-512.png,
# which the icon build publishes. The packaging tests must not depend on that
# build having run, so they point POMODOIST_ICON at a stand-in.
flavor_icon="$test_root/flavor-icon.png"
printf 'png\n' > "$flavor_icon"

gstreamer_plugins=(
  libgstaudioconvert.so
  libgstaudiofx.so
  libgstaudioresample.so
  libgstautodetect.so
  libgstcoreelements.so
  libgstplayback.so
  libgstpulseaudio.so
  libgsttypefindfunctions.so
  libgstvolume.so
  libgstwavparse.so
)
for plugin in "${gstreamer_plugins[@]}"; do
  printf 'plugin %s\n' "$plugin" > "$plugin_dir/$plugin"
done
printf '#!/usr/bin/env sh\nexit 0\n' > "$scanner_dir/gst-plugin-scanner"
chmod 755 "$scanner_dir/gst-plugin-scanner"
printf '#!/usr/bin/env sh\nprintf "/missing/scanner/directory\\n"\n' \
  > "$fake_bin/pkg-config"
chmod 755 "$fake_bin/pkg-config"

PATH="$fake_bin:$PATH" \
POMODOIST_LINUX_BUNDLE="$bundle" \
POMODOIST_APPDIR="$appdir" \
POMODOIST_VERSION=1.0.0 \
POMODOIST_RELEASE_DATE=2026-08-17 \
POMODOIST_GSTREAMER_PLUGIN_SEARCH_ROOTS="$plugin_search_root" \
POMODOIST_GSTREAMER_SCANNER_SEARCH_ROOTS="$scanner_search_root" \
  "$script_dir/prepare_appdir.sh"

test -x "$appdir/AppRun"
test -x "$appdir/usr/lib/pomodoist/pomodoist"
test "$(cat "$appdir/usr/lib/pomodoist/data/example.txt")" = 'asset'
test "$(cat "$appdir/usr/lib/pomodoist/lib/example.so")" = 'library'
test "$(cat "$appdir/usr/lib/pomodoist/lib/libgtk-layer-shell.so.0")" = 'layer-shell-runtime'
test ! -L "$appdir/usr/lib/pomodoist/lib/libgtk-layer-shell.so.0"
test -s "$appdir/usr/lib/pomodoist/data/gnome-extension/pomo@pomodoist.com.shell-extension.zip"
test -s "$appdir/usr/lib/pomodoist/data/gnome-extension/pomo@pomodoist.com/metadata.json"
test -f "$appdir/usr/share/licenses/gtk-layer-shell/LICENSE_LGPL.txt"
test -f "$appdir/usr/share/licenses/gtk-layer-shell/LICENSE_GPL.txt"
test -f "$appdir/usr/share/licenses/gtk-layer-shell/LICENSE_MIT.txt"
test -f "$appdir/usr/share/licenses/gtk-layer-shell/NOTICE"
test -s "$appdir/usr/share/licenses/wayland-protocols/LICENSE-relative-pointer"
test -s "$appdir/usr/share/licenses/wayland-protocols/LICENSE-xdg-output"
test -L "$appdir/usr/bin/pomodoist"
test "$(readlink "$appdir/usr/bin/pomodoist")" = '../lib/pomodoist/pomodoist'

desktop_file="$appdir/com.finchforge.pomodoist.desktop"
metadata_file="$appdir/usr/share/metainfo/com.finchforge.pomodoist.appdata.xml"
test -f "$desktop_file"
test -f "$appdir/com.finchforge.pomodoist.png"
test -f "$appdir/usr/share/applications/com.finchforge.pomodoist.desktop"
test -f "$appdir/usr/share/icons/hicolor/512x512/apps/com.finchforge.pomodoist.png"
grep -Fqx 'Exec="pomodoist" %u' "$desktop_file"
grep -Fq '<release version="1.0.0" date="2026-08-17"/>' "$metadata_file"
desktop-file-validate "$desktop_file"
appstreamcli validate --no-net "$metadata_file"

# A non-production flavor keeps the same AppDir layout and the same binary name,
# and only its identifying metadata changes, so the three AppImages can be
# installed side by side.
for flavor in development staging; do
  application_id="$(pomodoist_flavor_application_id "$flavor")"
  display_name="$(pomodoist_flavor_display_name "$flavor")"
  url_scheme="$(pomodoist_flavor_url_scheme "$flavor")"
  flavor_appdir="$test_root/$flavor AppDir"

  POMODOIST_FLAVOR="$flavor" \
  POMODOIST_LINUX_BUNDLE="$bundle" \
  POMODOIST_APPDIR="$flavor_appdir" \
  POMODOIST_ICON="$flavor_icon" \
  POMODOIST_VERSION=1.0.0 \
  POMODOIST_RELEASE_DATE=2026-08-17 \
  POMODOIST_GSTREAMER_PLUGIN_DIR="$plugin_dir" \
  POMODOIST_GSTREAMER_SCANNER="$scanner_dir/gst-plugin-scanner" \
    "$script_dir/prepare_appdir.sh"

  flavor_desktop="$flavor_appdir/$application_id.desktop"
  flavor_metadata="$flavor_appdir/usr/share/metainfo/$application_id.appdata.xml"
  test -x "$flavor_appdir/usr/lib/pomodoist/pomodoist"
  test -L "$flavor_appdir/usr/bin/pomodoist"
  test -f "$flavor_desktop"
  test -f "$flavor_appdir/$application_id.png"
  test -f "$flavor_appdir/usr/share/applications/$application_id.desktop"
  test -f "$flavor_appdir/usr/share/icons/hicolor/512x512/apps/$application_id.png"
  test ! -e "$flavor_appdir/com.finchforge.pomodoist.desktop"
  test "$(cat "$flavor_appdir/usr/lib/pomodoist/data/example.txt")" = 'asset'
  grep -Fqx "Name=$display_name" "$flavor_desktop"
  grep -Fqx "Icon=$application_id" "$flavor_desktop"
  grep -Fqx "StartupWMClass=$application_id" "$flavor_desktop"
  grep -Fqx "MimeType=x-scheme-handler/$url_scheme;" "$flavor_desktop"
  grep -Fqx 'Exec="pomodoist" %u' "$flavor_desktop"
  grep -Fq "<id>$application_id</id>" "$flavor_metadata"
  grep -Fq "<name>$display_name</name>" "$flavor_metadata"
  grep -Fq "<launchable type=\"desktop-id\">$application_id.desktop</launchable>" \
    "$flavor_metadata"
  desktop-file-validate "$flavor_desktop"
  appstreamcli validate --no-net "$flavor_metadata"
done

POMODOIST_LINUX_BUNDLE="$bundle" \
POMODOIST_APPDIR="$test_root/RC.AppDir" \
POMODOIST_VERSION=1.0.3-rc.1 \
POMODOIST_RELEASE_DATE=2026-08-17 \
POMODOIST_GSTREAMER_PLUGIN_DIR="$plugin_dir" \
POMODOIST_GSTREAMER_SCANNER="$scanner_dir/gst-plugin-scanner" \
  "$script_dir/prepare_appdir.sh"
rc_metadata="$test_root/RC.AppDir/usr/share/metainfo/com.finchforge.pomodoist.appdata.xml"
grep -Fq '<release version="1.0.3-rc.1" date="2026-08-17"/>' "$rc_metadata"
appstreamcli validate --no-net "$rc_metadata"

for plugin in "${gstreamer_plugins[@]}"; do
  test -f "$appdir/usr/lib/gstreamer-1.0/$plugin"
done
test -x "$appdir/usr/lib/gstreamer-1.0/gst-plugin-scanner"

runtime_output="$(
  env -u APPDIR -u LD_LIBRARY_PATH -u GST_PLUGIN_SYSTEM_PATH_1_0 -u XDG_DATA_DIRS \
    "$appdir/AppRun" 'pomodoist://focus'
)"
grep -Fqx 'argument=pomodoist://focus' <<< "$runtime_output"
grep -Fqx "appdir=$appdir" <<< "$runtime_output"
grep -Fqx \
  "ld-library-path=$appdir/usr/lib/pomodoist/lib:$appdir/usr/lib" \
  <<< "$runtime_output"
grep -Fqx "gst-plugin-path=$appdir/usr/lib/gstreamer-1.0" <<< "$runtime_output"

# Unset and empty XDG_DATA_DIRS both mean the XDG default search path. Keep
# host MIME data and icons visible after adding the application's own data.
grep -Fqx "xdg-data-dirs=$appdir/usr/share:/usr/local/share:/usr/share" \
  <<< "$runtime_output"
empty_data_dirs_output="$(
  env -u APPDIR XDG_DATA_DIRS= "$appdir/AppRun" 'pomodoist://focus'
)"
grep -Fqx "xdg-data-dirs=$appdir/usr/share:/usr/local/share:/usr/share" \
  <<< "$empty_data_dirs_output"

custom_data_dirs_output="$(
  env -u APPDIR XDG_DATA_DIRS=/custom/share:/another/share \
    "$appdir/AppRun" 'pomodoist://focus'
)"
grep -Fqx "xdg-data-dirs=$appdir/usr/share:/custom/share:/another/share" \
  <<< "$custom_data_dirs_output"

invalid_appdir="$test_root/invalid AppDir"
if POMODOIST_LINUX_BUNDLE="$test_root/missing bundle" \
  POMODOIST_APPDIR="$invalid_appdir" \
  POMODOIST_VERSION=1.0.0 \
  POMODOIST_RELEASE_DATE=2026-08-17 \
  POMODOIST_GSTREAMER_PLUGIN_DIR="$plugin_dir" \
  "$script_dir/prepare_appdir.sh" > /dev/null 2>&1; then
  echo 'prepare_appdir.sh unexpectedly accepted a missing Flutter bundle' >&2
  exit 1
fi
test ! -e "$invalid_appdir"

printf '#!/usr/bin/env bash\nexit 128\n' > "$fake_bin/git"
printf '#!/usr/bin/env bash\nexit 0\n' > "$fake_bin/linuxdeploy"
printf '#!/usr/bin/env bash\n' > "$fake_bin/appimagetool"
printf 'test "$ARCH" = "$(uname -m)" || exit 1\n' >> "$fake_bin/appimagetool"
printf 'test -z "${VERSION+x}" || exit 1\n' >> "$fake_bin/appimagetool"
printf 'test "${SOURCE_DATE_EPOCH:-}" = "1786924800"\n' >> "$fake_bin/appimagetool"
printf 'case " $* " in *" --no-appstream "*) ;; *) exit 2 ;; esac\n' \
  >> "$fake_bin/appimagetool"
printf 'output="${@: -1}"\n: > "$output"\nchmod 755 "$output"\n' \
  >> "$fake_bin/appimagetool"
chmod 755 "$fake_bin/git" "$fake_bin/linuxdeploy" "$fake_bin/appimagetool"
printf 'runtime\n' > "$test_root/runtime-$machine"

source_archive_output="$test_root/source archive output"
env -u SOURCE_DATE_EPOCH \
VERSION=1.0.0 \
PATH="$fake_bin:$PATH" \
POMODOIST_LINUX_BUNDLE="$bundle" \
POMODOIST_APPIMAGE_OUTPUT_DIR="$source_archive_output" \
POMODOIST_VERSION=1.0.0 \
POMODOIST_RELEASE_DATE=2026-08-17 \
POMODOIST_GSTREAMER_PLUGIN_DIR="$plugin_dir" \
POMODOIST_GSTREAMER_SCANNER="$scanner_dir/gst-plugin-scanner" \
POMODOIST_LINUXDEPLOY="$fake_bin/linuxdeploy" \
POMODOIST_APPIMAGETOOL="$fake_bin/appimagetool" \
POMODOIST_APPIMAGE_RUNTIME="$test_root/runtime-$machine" \
  "$script_dir/build_appimage.sh"
test -x "$source_archive_output/Pomodoist-$machine.AppImage"
(
  cd -- "$source_archive_output"
  sha256sum --check Pomodoist-$machine.AppImage.sha256
)

# A flavored build writes the flavor's file name into the same output directory,
# so the three AppImages sit next to each other and the published production name
# stays untouched.
development_output="$test_root/development archive output"
env -u SOURCE_DATE_EPOCH \
PATH="$fake_bin:$PATH" \
POMODOIST_FLAVOR=development \
POMODOIST_LINUX_BUNDLE="$bundle" \
POMODOIST_APPIMAGE_OUTPUT_DIR="$development_output" \
POMODOIST_ICON="$flavor_icon" \
POMODOIST_VERSION=1.0.0 \
POMODOIST_RELEASE_DATE=2026-08-17 \
POMODOIST_GSTREAMER_PLUGIN_DIR="$plugin_dir" \
POMODOIST_GSTREAMER_SCANNER="$scanner_dir/gst-plugin-scanner" \
POMODOIST_LINUXDEPLOY="$fake_bin/linuxdeploy" \
POMODOIST_APPIMAGETOOL="$fake_bin/appimagetool" \
POMODOIST_APPIMAGE_RUNTIME="$test_root/runtime-$machine" \
  "$script_dir/build_appimage.sh"
test -x "$development_output/Pomodoist-Dev-$machine.AppImage"
test ! -e "$development_output/Pomodoist-$machine.AppImage"
(
  cd -- "$development_output"
  sha256sum --check Pomodoist-Dev-$machine.AppImage.sha256
)

# A flavor that disagrees with the bundle it is handed would name the artifact
# after one flavor and package the other, so it is refused.
if POMODOIST_FLAVOR=staging \
  POMODOIST_LINUX_BUNDLE="$test_root/production bundle/linux/x64/production/release/bundle" \
  POMODOIST_APPIMAGE_OUTPUT_DIR="$test_root/mismatch archive output" \
  "$script_dir/build_appimage.sh" > /dev/null 2>&1; then
  echo 'build_appimage.sh unexpectedly accepted a mismatched flavor' >&2
  exit 1
fi
test ! -e "$test_root/mismatch archive output"

echo 'Linux AppImage AppDir contract passed.'
