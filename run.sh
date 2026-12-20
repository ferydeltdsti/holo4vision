#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
image="${HOLO4VISION_IMAGE:-holo4vision-sdk:1.0.0}"
args=(--rm --gpus all --ipc=host --ulimit memlock=-1 --ulimit stack=67108864
  --user "$(id -u):$(id -g)"
  -e NVIDIA_DRIVER_CAPABILITIES=all -e HOME=/tmp
  -v "$PWD:/workspace" -w /workspace)
if [[ -t 0 && -t 1 ]]; then args+=(-it); fi
while [[ "${1:-}" == --camera || "${1:-}" == --display ]]; do
  case "$1" in
    --camera) args+=(--device /dev/video0 --group-add "$(stat -c %g /dev/video0)") ;;
    --display)
      : "${DISPLAY:?Set DISPLAY to the authorized host X11/XWayland display}"
      args+=(-e "DISPLAY=$DISPLAY" -v /tmp/.X11-unix:/tmp/.X11-unix:ro)
      display_auth_file="${XAUTHORITY:-${HOME}/.Xauthority}"
      if [[ -f "$display_auth_file" ]]; then
        args+=(-e XAUTHORITY=/tmp/holo4vision.xauthority -v "$display_auth_file:/tmp/holo4vision.xauthority:ro")
      fi ;;
  esac
  shift
done
if (($# == 0)); then set -- bash; fi
exec docker run "${args[@]}" "$image" "$@"
