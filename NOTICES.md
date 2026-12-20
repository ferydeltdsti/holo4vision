Holo4Vision binary SDK distribution candidate

Built-in implementations are distributed as binaries. Public headers, the example
operator and scripts are intentionally visible so users can extend the runtime.
They are interface/example material, not the source of the built-in operators.

Before publishing, the owner must supply proprietary license terms granting the
intended free use and SDK development rights, and decide redistribution rights.
No new license grant for Holo4Vision is created by this deployment directory.
A public GitHub repository does not itself define those rights.

Bundled third-party notices are under share/licenses (nlohmann JSON: MIT;
ZXing: Apache-2.0). The NVIDIA Holoscan container, CUDA, GStreamer, PNG,
Tesseract and other dependencies retain their own terms and notices. The image
inherits dependency files/notices from its base and Ubuntu packages. Review the
complete release dependency obligations before public distribution; these two
bundled notices are not a complete container license inventory. OCR English data
is downloaded from tesseract-ocr/tessdata_best by the Dockerfile.
