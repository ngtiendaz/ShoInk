#!/bin/zsh
# Typecheck một phần mã nguồn ShoInk với cài đặt giống target app (báo cả warning).
# Dùng: tools/dev/typecheck.sh <thư-mục-hoặc-file> ...   (đường dẫn tính từ gốc repo)
set -e
cd "${0:A:h}/../.."
SDK=$(xcrun --sdk iphonesimulator --show-sdk-path)
files=()
for p in "$@"; do
  if [[ -d "$p" ]]; then files+=(${(f)"$(find "$p" -name '*.swift')"}); else files+=("$p"); fi
done
xcrun swiftc -typecheck -sdk "$SDK" -target arm64-apple-ios26.2-simulator -swift-version 5 \
  -default-isolation MainActor \
  -enable-upcoming-feature InferIsolatedConformances \
  -enable-upcoming-feature NonisolatedNonsendingByDefault \
  "${files[@]}" && echo "TYPECHECK OK (${#files[@]} files)"
