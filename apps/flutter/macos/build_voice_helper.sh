#!/bin/bash
set -euo pipefail

# ggml selects arch-specific CPU sources at configure time. Build the slices
# separately even when Xcode is creating a universal DMG.
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
source_dir="$SRCROOT/../desktop/gguf"
destination="$TARGET_BUILD_DIR/$EXECUTABLE_FOLDER_PATH/pomodoist_gguf"
resources="$TARGET_BUILD_DIR/$UNLOCALIZED_RESOURCES_FOLDER_PATH/licenses"
slices=()
for arch in $ARCHS; do
  work="$PROJECT_TEMP_DIR/voice-$arch"
  cmake -S "$source_dir" -B "$work" -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_OSX_ARCHITECTURES="$arch" -DCMAKE_SYSTEM_PROCESSOR="$arch" \
    -DCMAKE_OSX_DEPLOYMENT_TARGET="$MACOSX_DEPLOYMENT_TARGET" \
    -DCMAKE_INSTALL_PREFIX="$work/stage"
  cmake --build "$work" --target pomodoist_gguf --parallel 6
  cmake --install "$work" --component Runtime
  slices+=("$work/stage/pomodoist_gguf")
done
mkdir -p "$(dirname "$destination")" "$resources"
ditto "$work/stage/data/licenses" "$resources"
lipo -create "${slices[@]}" -output "$destination"
if [[ "${CODE_SIGNING_ALLOWED:-YES}" != NO ]]; then
  options=()
  if [[ "$CONFIGURATION" != *-Direct-* ]]; then
    options+=(--entitlements "$SRCROOT/Runner/VoiceModelHelper.entitlements")
  fi
  codesign --force --sign "${EXPANDED_CODE_SIGN_IDENTITY:--}" \
    ${options[@]+"${options[@]}"} "$destination"
fi
