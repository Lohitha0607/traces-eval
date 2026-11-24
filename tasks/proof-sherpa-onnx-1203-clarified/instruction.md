The repository is at `/workspace/sherpa-onnx`. Resolve this GitHub issue:

# Feature Request: Add support for `sherpa-onnx-zipformer-ja-reazonspeech-2024-08-01`

## Description
I would like to request support for the new Japanese offline transducer model: **`sherpa-onnx-zipformer-ja-reazonspeech-2024-08-01`**.

Currently, this model is not available in the supported models list for Android APK generation or the Kotlin API.

## Proposed Changes
It would be beneficial to integrate this model into the library ecosystem:

1.  **Android APK Support**: Please update the APK generation scripts (e.g., `scripts/apk/generate-vad-asr-apk-script.py`) to include this model so users can generate Android demos for it.
2.  **Kotlin API**: Update `OfflineRecognizer.kt` to include a configuration entry for this model, allowing it to be loaded via the standard model selection interface.
3.  **CI Testing**: Add a test case to the offline transducer test suite (e.g., `.github/scripts/test-offline-transducer.sh`) to ensure the model downloads and runs correctly on supported platforms (Linux/macOS).

This addition would greatly improve Japanese ASR capabilities within `sherpa-onnx`.

## Additional detail
The tests for this change rely on these exact names and values, which the solution must provide: `zipformer_reazonspeech`.
