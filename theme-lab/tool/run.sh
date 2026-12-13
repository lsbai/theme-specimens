#!/usr/bin/env bash
set -euo pipefail
project_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
workspace_root="$(cd "$project_root/.." && pwd)"
if [[ -d "$workspace_root/.toolchains/android-sdk" ]]; then
    export ANDROID_HOME="$workspace_root/.toolchains/android-sdk"
    export ANDROID_USER_HOME="$workspace_root/.toolchains/android-user"
    export GRADLE_USER_HOME="$workspace_root/.toolchains/gradle-home"
    export PUB_CACHE="$workspace_root/.toolchains/pub-cache"
fi
export PUB_HOSTED_URL=https://pub.flutter-io.cn
export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
export FLUTTER_SUPPRESS_ANALYTICS=true
export DART_SUPPRESS_ANALYTICS=true
export CI=true
cd "$project_root"
flutter_bin="${FLUTTER_BIN:-$workspace_root/.toolchains/flutter/bin/flutter}"
if [[ ! -x "$flutter_bin" ]]; then
    flutter_bin="$(command -v flutter)"
fi
exec "$flutter_bin" --suppress-analytics --no-version-check "$@"
