#!/usr/bin/env bash
# Scope the loader and data paths to one command, never to the login shell.
set -euo pipefail
die() { printf '[FAIL] %s\n' "$*" >&2; exit 1; }
[[ $# -ge 2 ]] || die "用法: bash scripts/run.sh <运行目录> <命令> [参数...]"
root=$(cd -- "$1" && pwd -P) || die "找不到运行目录"
shift
[[ $root != *:* && $root != *';'* ]] || die "运行目录不能含冒号或分号"
[[ -s "$root/lib/libgdal.so.31" && -d "$root/share/gdal" && -s "$root/share/proj/proj.db" ]] ||
    die "目录不完整，需 lib/libgdal.so.31、share/gdal 和 share/proj/proj.db"
for lib in "$root"/lib/{ld-linux*,ld-*.so*,libc.so*,libc-*.so*,libdl.so*,libm.so*,libpthread.so*,libresolv.so*,librt.so*,libnss_*.so*,libutil.so*}; do
    [[ ! -e $lib && ! -L $lib ]] || die "发现系统核心库 ${lib##*/}，请先使用 prepare.sh 生成独立副本"
done
export GDAL_HOME="$root" GDAL_DATA="$root/share/gdal"
export PROJ_DATA="$root/share/proj" PROJ_LIB="$root/share/proj" PROJ_NETWORK=OFF
export PATH="$root/bin:$PATH"
export LD_LIBRARY_PATH="$root/lib:$root/java"
exec "$@"
