#!/usr/bin/env bash
# Installed as check.sh in the root of a release archive.
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
case "${1:-auto}" in
    auto)
        if command -v java >/dev/null && command -v javac >/dev/null; then
            set -- --java
        else
            printf '[INFO] 未找到完整 JDK，仅检查命令行。安装 JDK 后执行 bash check.sh --java\n'
            set -- --cli
        fi ;;
    --cli|--java) ;;
    *) printf '用法: bash check.sh [--cli|--java]\n' >&2; exit 2 ;;
esac
if [[ $1 == --java ]]; then
    exec bash "$root/scripts/check.sh" "$root" --java "$root/java/gdal.jar"
fi
exec bash "$root/scripts/check.sh" "$root"
