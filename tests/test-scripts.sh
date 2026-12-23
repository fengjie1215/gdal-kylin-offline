#!/usr/bin/env bash
# Linux-only contract tests. Fixtures contain plain text, never real GDAL binaries.
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
src="$tmp/原始 目录"
dst="$tmp/runtime with spaces"
mkdir -p "$src"/{bin,lib,java,share/gdal,share/proj}
for name in gdalinfo gdal_create gdaltransform; do
    printf 'fixture\n' > "$src/bin/$name"
done
printf 'geometry\n' > "$src/lib/libgdal.so.31"
cp "$src/lib/libgdal.so.31" "$src/lib/libgdal.so.31.0.0"
ln -s libgdal.so.31 "$src/lib/libgdal.so"
printf 'system\n' > "$src/lib/libc.so.6"
printf 'dev\n' > "$src/lib/libgdal.a"
printf 'jni\n' > "$src/java/libgdalalljni.so"
printf 'fake db\n' > "$src/share/proj/proj.db"
reject() {
    if "$@" > "$tmp/err" 2>&1; then
        printf '意外成功: %s\n' "$*" >&2
        exit 1
    fi
    grep -Fq '[FAIL]' "$tmp/err" || { cat "$tmp/err" >&2; exit 1; }
}
reject bash scripts/prepare.sh "$src" "$src/nested"
reject bash scripts/run.sh "$src" /bin/true
bash scripts/prepare.sh "$src" "$dst"
reject bash scripts/prepare.sh "$src" "$dst"
[[ -f "$src/lib/libc.so.6" && ! -e "$dst/lib/libc.so.6" && ! -e "$dst/lib/libgdal.a" ]]
[[ -x $dst/bin/gdalinfo && -f $dst/java/libgdalalljni.so ]]
[[ $(find "$dst/lib" -type l | wc -l) -eq 2 ]]
mv -- "$dst" "$tmp/relocated"
dst="$tmp/relocated"
cmp "$src/lib/libgdal.so.31" "$dst/lib/libgdal.so.31.0.0"
export GDAL_DATA=sentinel
bash scripts/run.sh "$dst" /bin/bash -c '
    [[ $GDAL_DATA == "$1/share/gdal" && $PROJ_LIB == "$1/share/proj" &&
       $PROJ_DATA == "$PROJ_LIB" && $PROJ_NETWORK == OFF &&
       $LD_LIBRARY_PATH == "$1/lib:$1/java" && $2 == "a b" ]]' _ "$dst" "a b"
[[ $GDAL_DATA == sentinel ]]
(
    source scripts/env.sh "$dst"
    saved="$LD_LIBRARY_PATH"
    source scripts/env.sh "$dst"
    [[ $saved == "$LD_LIBRARY_PATH" && $GDAL_HOME == "$dst" && $PROJ_LIB == "$dst/share/proj" ]]
    [[ $(command -v gdalinfo) == "$dst/bin/gdalinfo" ]]
)
reject bash scripts/check.sh "$dst" --bad-option
reject bash scripts/check.sh "$dst"
mv "$dst/share/proj/proj.db" "$dst/share/proj/proj.db.bak"
reject bash scripts/run.sh "$dst" /bin/true
ln -s /etc/hosts "$src/share/proj/outside"
reject bash scripts/prepare.sh "$src" "$tmp/not-created"
[[ ! -e $tmp/not-created ]]
printf '[PASS] 输入保护、去重、重定位、变量隔离和异常路径\n'
