# Build context: this GitHub directory only. No private repository is copied.
ARG HOLOSCAN_IMAGE=nvcr.io/nvidia/clara-holoscan/holoscan:v4.5.0-cuda12-dgpu@sha256:762e6b729d76d33d4a095f4707ea777b9e74121f6a5f4a50b330f8c6ca4451d6
FROM ${HOLOSCAN_IMAGE} AS sdk_download
ARG SDK_URL
ARG SDK_SHA256
SHELL ["/bin/bash", "-o", "pipefail", "-c"]
RUN test -n "${SDK_URL}" && [[ "${SDK_SHA256}" =~ ^[a-fA-F0-9]{64}$ ]] && \
    curl --fail --location --retry 3 "${SDK_URL}" -o /tmp/sdk.tar.gz && \
    printf '%s  /tmp/sdk.tar.gz\n' "${SDK_SHA256}" | sha256sum --check - && \
    mkdir -p /opt/holo4vision && \
    tar --extract --gzip --file /tmp/sdk.tar.gz --strip-components=1 \
        --directory /opt/holo4vision --no-same-owner && \
    test -x /opt/holo4vision/bin/holo4vision_run

FROM ${HOLOSCAN_IMAGE}
SHELL ["/bin/bash", "-o", "pipefail", "-c"]
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
      build-essential cmake ninja-build pkg-config curl ca-certificates \
      libpng-dev libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev \
      gstreamer1.0-plugins-base gstreamer1.0-plugins-good gstreamer1.0-tools \
      libtesseract-dev tesseract-ocr-eng v4l-utils \
      python3-venv python3-numpy python3-pil python3-opencv python3-jsonschema \
    && rm -rf /var/lib/apt/lists/*
COPY --from=sdk_download /opt/holo4vision /opt/holo4vision
# Keep Ubuntu OpenCV with its matching NumPy instead of the base SDK's NumPy.
RUN /usr/bin/python3 -m venv --without-pip /opt/holo4vision/python && \
    /opt/holo4vision/python/bin/python3 -c \
      'import pathlib, site; (pathlib.Path(site.getsitepackages()[0]) / "ubuntu-packages.pth").write_text("/usr/lib/python3/dist-packages\n")' && \
    /opt/holo4vision/python/bin/python3 -c 'import cv2, numpy, PIL, jsonschema'
# The same pinned English model used by the development build.
RUN mkdir -p /opt/holo4vision/share/tessdata && \
    curl --fail --location --retry 3 \
      https://raw.githubusercontent.com/tesseract-ocr/tessdata_best/main/eng.traineddata \
      -o /opt/holo4vision/share/tessdata/eng.traineddata && \
    echo '8280aed0782fe27257a68ea10fe7ef324ca0f8d85bd2fd145d1c2b560bcb66ba  /opt/holo4vision/share/tessdata/eng.traineddata' | sha256sum --check -
ENV PATH=/opt/holo4vision/python/bin:/opt/holo4vision/bin:${PATH} \
    CMAKE_PREFIX_PATH=/opt/holo4vision:/opt/nvidia/holoscan \
    LD_LIBRARY_PATH=/opt/holo4vision/lib:${LD_LIBRARY_PATH} \
    TESSDATA_PREFIX=/opt/holo4vision/share/tessdata
RUN mkdir -p /workspace && chmod 1777 /workspace
# UID can be overridden at run time by run.sh to match the host.
USER 1000:1000
WORKDIR /workspace
CMD ["bash"]
