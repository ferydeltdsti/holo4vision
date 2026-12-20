# Deployment validation — 2026-12-20

Image: `holo4vision-sdk:1.0.0`

Image ID: `sha256:df14ce66f0ffcca0d6ff1387dff39fd53d94819f3969cf33c8ea77303f42852c`

SDK: `holo4vision-sdk-1.0.0-linux-x86_64-cuda12.8.tar.gz`

SDK SHA256: `017ed20f79eccdf42e480d88665ceecd0aba2c4406e723d0d1e41aea54861195`

Validated on this x86_64 Ubuntu PC with its NVIDIA GTX 1650 Ti (SM75):

- Image built from the deployment-only context and a checksum-verified SDK
  download. A deliberately wrong checksum was rejected for the full SDK archive.
  Download hosting was a temporary localhost HTTP server; GitHub is not configured.
- SDK file checksums and ELF dependencies passed. All 44 plugin descriptors loaded.
- A custom passthrough operator compiled against only the public SDK headers and
  libraries. Its pipeline produced the same PNG as the built-in edge pipeline.
- All 19 original example directories and 346 source assets are present, together
  with the original shared input recordings, model files and preparation scripts.
  Images, models and ZIP files remain byte-identical. ZIP payloads contain only PNGs.
- All original source examples remain unchanged. All numeric/boolean parameters in
  copied JSON files match the originals. Only deployment paths, launch scripts and
  corresponding configuration/provenance hashes were adapted.
- All 18 main recipes and two retained training recipes passed structural validation.
  Original provenance checks passed for every recording-ready example.
- Native CLI calls run inside the SDK image, without nested Docker or private sources.
  Ubuntu OpenCV/NumPy/Pillow/jsonschema use an isolated Python environment under
  `/opt/holo4vision/python`.

All 13 recording-ready file examples completed successfully. Native color
training and its rerun also passed (10 output frames, 16/16 checks). The final image
was checked from an initially empty workspace populated only from its installed
SDK: all SDK file hashes, ELF dependencies, 44-plugin discovery, custom compilation,
20 recipe validations, shared dictionaries, native training and its rerun passed.

The complete replay batch ran on image
`a8bbd4751d9e887be657fc066fd0993ce122812e70609d1ffef58c8f0637cc27`.
Training exposed a dependency on five top-level result dictionaries. Those files
were added under `examples/shared/`, and the helper was redirected there. Native
binary, model, input and main recipe hashes remained identical. The corrected
training workflow and the SDK checks above were rerun on the final image.

Original finite camera examples also passed on the final image: one actual
1920x1200 YUYV frame and one 1920x1200 MJPG frame using GStreamer `jpegdec` from
`/dev/video0`, with unchanged exposure/gain controls. This is a functional smoke
test, not a sustained frame-rate or physical inspection qualification.

Replay results:

| Example | Run result |
| --- | --- |
| `configured_edges` | PASS |
| `configured_pcb_text` | PASS |
| `pcb_r2_inspection` | PASS |
| `pcb_c2_blob_inspection` | PASS |
| `pcb_bplus_patch` | PASS |
| `pcb_preprocessing` | PASS |
| `pcb_alignment_comparison` | PASS |
| `pcb_threshold_inspection` | PASS |
| `pcb_color_check` | PASS |
| `pcb_label_verification` | PASS |
| `pcb_code_verification` | PASS |
| `pcb_frame_group` | PASS |
| `pcb_line_inspection` | PASS |


The original example coverage remains 42/44 operator types; `text_locator` and
`text_reader` are absent from the original example recipes. Their binaries are
included and load successfully. Coverage remains explicitly incomplete; no existing
coverage expectation or inspection threshold was weakened.

`pcb_reference_defects` still requires independent physical good/holdout parts.
`pcb_surface_replay` still requires real directional lighting captures. Both retain
the original pending-acquisition guards. Historical reports and candidate training
files are retained as supplied; structural validation does not qualify historical
candidate calibration or supply missing candidate acquisition assets.

The source-isolated workspace contains only SDK examples/templates and test
harnesses. Generated output/log/build/cache files are excluded from the release
archives. Input photos are now intentionally included, as requested. No private
built-in operator/kernel sources or internal operator headers are distributed.

Visible GUI rendering, MJPEG hardware decoding, other GPU models, sustained camera
frame rates and production measurement accuracy are not qualified by this packaging
validation. No GitHub upload has been performed.

Maintainer logs (ignored): `image-final-build.log`, `final-sdk-validation.log`,
`project-examples-validation.log`, `training-validation.log`,
`checksum-all-examples-negative.log`, `final-camera-yuyv.log` and
`final-camera-mjpeg.log`. Full recordings and generated reports remain in the
isolated local test workspaces. No generated test capture is packaged.

Distribution update: the binary SDK tarball and its checksum are the only release
artifacts. The separate deployment archive and its exporter were removed. The
Dockerfile remains a plain file that downloads the SDK. `tools/test-image.sh` now
initializes its empty workspace directly from `/opt/holo4vision` in the image;
there is no dependency on another archive. The SDK bytes and checksum are unchanged.

SDK-only workflow verification passed: `tools/test-image.sh` populated a fresh
workspace from the installed SDK, verified all manifest file hashes and ELF
runtime dependencies, loaded 44 plugins, ran the edge pipeline, compiled the
external operator and confirmed identical output from the custom pipeline.
The original SDK archive SHA256 was verified unchanged after removing the other
release archive. See `sdk-only-validation.log` for this check.

GitHub layout update: repository files now live in `deployment/github/`, and the
unchanged SDK/checksum are in its `release/` subdirectory for Release attachments.
Maintainer scripts were updated to read/write these paths. The SDK hash remained
`017ed20f79eccdf42e480d88665ceecd0aba2c4406e723d0d1e41aea54861195`.
The relocated launcher passed the SDK-only smoke test, plugin discovery, native
pipeline execution and external-operator compilation. See the private
`deployment/github-layout-validation.log` for this run.
