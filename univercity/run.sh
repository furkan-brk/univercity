#!/bin/bash
# Clean flutter run - filters out TECNO/vendor noise
flutter run --dart-define=API_BASE_URL=https://wanna-verification-technologies-draw.trycloudflare.com/api/v1 "$@" 2>&1 | grep -v -E \
  "gralloc|BLAST|libMEOW|ApkAssets|ImeTracker|InputMethod|WindowOnBack|config_debug|BufferQueue|OpenGLRenderer|AHardwareBuffer|GraphicBuffer|Choreographer|FBI |libc |libmbrainSDK|ProfileInstaller|TranClass|os\.LiceInfo|ScrollIdentify|TranFling|TranActivity|InsetsController|AssistStructure|hw-ProcessState|mple\.univercity|Compiler allocated|DpiHelper|meow "