# Holo4Vision binary developer SDK 1.0.0

Linux x86_64, NVIDIA Holoscan 4.5.0, CUDA toolkit 12.8.93, native runtime ABI 2.
Use the accompanying deployment Dockerfile. Keep the SDK under /opt/holo4vision.

The SDK contains the JSON runner, 44 precompiled plugins, shared runtimes, eight
native training/calibration tools, public integration headers, CMake package,
schema, all 19 project example directories and a custom-operator template. Internal operator and
CUDA kernel sources are excluded. The public glue headers and sample are visible.
See NOTICES.md for the publication/license checkpoint.

Copy the examples and custom-operators directories into /workspace to edit them.
Create /workspace/output and /workspace/log. Run examples/run.sh sdk_edges.
Build an extension with custom-operators/build.sh, then run
examples/run.sh sdk_custom. The template preserves the nine standard frame tensors.
Use find_package(Holo4Vision 1 REQUIRED CONFIG) and holo4vision::runtime.
Rebuild extensions when the native ABI or matching Holoscan/CUDA toolchain changes.

The supplied template uses C++ and does not compile CUDA kernels. For custom
CUDA kernels enable CUDA in its CMake project and set CMAKE_CUDA_ARCHITECTURES
explicitly (for example 75-real;80-real;86-real;87-real;89-real;90;100-real;120).
Existing plugin binaries already contain that architecture selection. This is
an x86_64 SDK; Jetson ARM64 needs a separate binary release. GPU architecture
coverage does not imply every operator/hardware combination has been qualified.

Examples use config-relative input/output paths and explicit plugin paths.
Camera example: finite one-frame YUYV capture on /dev/video0 at 1920x1200/30 fps.
Check the camera's supported modes before changing settings. It writes edge output
without opening a display. All original example inputs, recipes, models and training/validation scripts are
included; old generated outputs and build caches are omitted. Physical capture
requirements and pending qualification remain unchanged. See examples/README.md. OCR recipes should set their model
path to /opt/holo4vision/share/tessdata/eng.traineddata if the operator requests an
explicit model location.
