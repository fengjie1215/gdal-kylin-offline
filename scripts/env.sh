#!/usr/bin/env bash
# Use "source ./env.sh" from the unpacked release, or
# "source scripts/env.sh /absolute/path/to/gdal" from the source checkout.
if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
    printf '%s\n' '请在 Bash 中执行 source ./env.sh，使变量在当前终端生效。' >&2
    exit 2
fi

_gdal_kylin_activate() {
    local root lib
    root=$(cd -- "$1" && pwd -P) || return 1
    if [[ "$root" == *:* || "$root" == *';'* ]]; then
        printf '%s\n' 'GDAL 路径不能包含冒号或分号' >&2
        return 1
    fi
    if [[ ! -x "$root/bin/gdalinfo" || ! -s "$root/lib/libgdal.so.31" ||
          ! -d "$root/share/gdal" || ! -s "$root/share/proj/proj.db" ]]; then
        printf 'GDAL 运行目录不完整或缺少执行权限: %s\n' "$root" >&2
        return 1
    fi
    for lib in "$root"/lib/{ld-linux*,ld-*.so*,libc.so*,libc-*.so*,libdl.so*,libm.so*,libpthread.so*,libresolv.so*,librt.so*,libnss_*.so*,libutil.so*}; do
        if [[ -e "$lib" || -L "$lib" ]]; then
            printf '检测到系统核心库 %s，已停止激活\n' "${lib##*/}" >&2
            return 1
        fi
    done
    export GDAL_HOME="$root" GDAL_DATA="$root/share/gdal"
    export PROJ_DATA="$root/share/proj" PROJ_LIB="$root/share/proj" PROJ_NETWORK=OFF
    if [[ "${PATH:-}:" != "$root/bin:"* ]]; then
        export PATH="$root/bin${PATH:+:$PATH}"
    fi
    if [[ "${LD_LIBRARY_PATH:-}:" != "$root/lib:$root/java:"* ]]; then
        export LD_LIBRARY_PATH="$root/lib:$root/java${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    fi
}
if [[ -x "$(dirname -- "${BASH_SOURCE[0]}")/bin/gdalinfo" ]]; then
    _gdal_kylin_root=$(dirname -- "${BASH_SOURCE[0]}")
else
    _gdal_kylin_root=${1:-.}
fi
if _gdal_kylin_activate "$_gdal_kylin_root"; then
    unset _gdal_kylin_root
    unset -f _gdal_kylin_activate
else
    unset _gdal_kylin_root
    unset -f _gdal_kylin_activate
    return 1
fi
