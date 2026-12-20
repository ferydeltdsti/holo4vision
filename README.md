# Holo4Vision developer/runtime SDK

Build the image from the binary SDK GitHub Release asset. All 19 project
examples and the custom-operator template are included in the SDK. Holo4Vision
installs under `/opt/holo4vision`; editable files live in `/workspace`.

## Build the developer/runtime image (recipient)

Place the Dockerfile, `.dockerignore`, `run.sh` and `sdk-release.env.example`
in a working directory. No private source mount is needed:

```bash
# Edit YOUR_ORG/YOUR_REPO in this file; the SDK checksum is already populated.
source sdk-release.env.example
docker build --network=host -t holo4vision-sdk:1.0.0 \
  --build-arg SDK_URL="$SDK_URL" --build-arg SDK_SHA256="$SDK_SHA256" .
```

The Dockerfile pins the base image digest and checks the SDK checksum before
extraction. Its context excludes everything except the Dockerfile. Users need an
x86_64 Linux PC, an NVIDIA GPU/compatible driver, Docker and NVIDIA Container
Toolkit. A first build downloads a large NVIDIA SDK base. The image contains the
compiler so users can build plugins; built-in implementations remain binary-only.

## Run examples and compile a custom operator

First copy the editable examples and operator template from the installed SDK
into the mounted workspace (once, in a new recipient workspace):

```bash
./run.sh bash -c 'cp -r /opt/holo4vision/examples . && cp -r /opt/holo4vision/custom-operators .'
```

This copies files from the installed image without another download. Skip this
step if your workspace already contains the folders; it can overwrite edits. Then run:

```bash
./run.sh bash examples/run.sh sdk_edges
./run.sh bash custom-operators/build.sh
./run.sh bash examples/run.sh sdk_custom
./run.sh --camera bash examples/run.sh sdk_camera
./run.sh bash examples/run.sh pcb_r2_inspection
./run.sh bash examples/pcb_color_check/train.sh
./run.sh --camera --display bash examples/run.sh configured_usb_viewer
```

Outputs appear in `output/`, manifests/profiles in `log/`. `sdk_edges` processes a
synthetic shape image. `sdk_custom` adds the compiled passthrough operator between
edge detection and image writing. The camera graph captures one frame and needs
`/dev/video0` and the configured YUYV mode; it opens no GUI. The wrapper maps the
host user's UID/GID and camera group. Use `./run.sh` for an interactive SDK shell.

All 19 original project example directories are under `examples/`, including shared
recordings, models, preparation/training, export and validation scripts. Paths and
launchers use the installed SDK. Shared result dictionaries needed by recipe
generation are bundled under `examples/shared/`. See `examples/README.md` and
`examples/deployment-catalog.json` for the full inventory. Reference-defect and
directional-surface examples retain their original acquisition requirements.

Custom source belongs in `custom-operators/`, build products in
`custom-operators/build/`, and installed custom `.so` files in
`custom-operators/plugins/`. Add new libraries and operators explicitly to pipeline
JSON. The system SDK directory can stay read-only; custom work never needs it
modified. Copy or adapt the passthrough CMake project for additional operators.

See `SDK_README.md` for ABI/toolchain and CUDA architecture details. This initial
release targets this x86_64 Holoscan environment; it does not replace the separate
Jetson build. Camera/hardware qualification is distinct from synthetic SDK tests.

## Files to upload

Commit this directory's small files to the GitHub repository: `Dockerfile`,
`.dockerignore`, `.gitignore`, `run.sh`, `sdk-release.env.example`, `README.md`,
`SDK_README.md`, `NOTICES.md` and `VALIDATION.md`. Add the owner's proprietary
free-use license terms before publication; see `NOTICES.md`.

The `release/` folder holds upload assets locally. Attach its SDK `.tar.gz` and
`.sha256` to GitHub Release `v1.0.0`; do not commit them into the source repository.
Replace `YOUR_ORG/YOUR_REPO` in `sdk-release.env.example` with that release location.
No private project sources, maintainer tools or separate deployment archive are
needed. See `VALIDATION.md` for the tested image and SDK checksum.
