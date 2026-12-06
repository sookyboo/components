SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
LOG_DIR="${BUILD_LOG_DIR:-$WORKSPACE_DIR/logs}"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/arm-build-$(date +%Y%m%d-%H%M%S).log"

# Keep the complete output in a file while showing it in the terminal.
exec > >(tee -a "$LOG_FILE") 2>&1
printf 'Build log: %s\n' "$LOG_FILE"

export ARM_BUILD_JOBS="${ARM_BUILD_JOBS:-4}"
export BUILD_TMPDIR="${BUILD_TMPDIR:-$WORKSPACE_DIR/.build-tmp}"
mkdir -p "$BUILD_TMPDIR"
export TMPDIR="$BUILD_TMPDIR"
export ESDE_BUILD_JOBS="$ARM_BUILD_JOBS"
export FLATPAK_USER_DIR="$WORKSPACE_DIR/.flatpak-user"
export FLATPAK_BUILDER_STATE_DIR="$WORKSPACE_DIR/.flatpak-builder-state"

cd "$SCRIPT_DIR"
build_status=0
for component in \
  retroarch framework pico-8 ppsspp ruffle scummvm \
  azahar dolphin melonds mame xemu portmaster \
  duckstation vita3k rpcs3 cemu steam-rom-manager es-de; do
  printf '\nBuilding %s for AArch64\n' "$component"
  if ! bash "linux-arm64/$component/build-component.sh"; then
    printf 'Build failed for %s; stopped the loop.\n' "$component" >&2
    build_status=1
    break
  fi
done
exit "$build_status"
