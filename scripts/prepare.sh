#!/usr/bin/env bash
# Build a private, relocatable runtime from a trusted directory. Never edit the input.
set -euo pipefail
die() { printf '[FAIL] %s\n' "$*" >&2; exit 1; }
[[ $# == 2 ]] || die "用法: bash scripts/prepare.sh <已解压目录> <新目录>"
src=$(cd -- "$1" && pwd -P) || die "找不到输入目录"
parent=$(cd -- "$(dirname -- "$2")" && pwd -P) || die "请先创建输出的父目录"
dst="$parent/$(basename -- "$2")"
[[ ! -e $dst && ! -L $dst ]] || die "目标已存在，拒绝覆盖: $dst"
[[ "$dst/" != "$src/"* ]] || die "请把目标目录放在输入目录之外"
[[ $dst != *:* && $dst != *';'* ]] || die "输出路径中不能有冒号或分号"
for item in bin/gdalinfo bin/gdal_create bin/gdaltransform lib/libgdal.so.31 share/proj/proj.db; do
    [[ -s $src/$item ]] || die "缺少 $item，请选中包含 bin、lib、share 的目录"
done
[[ -d $src/share/gdal ]] || die "缺少 share/gdal"
umask 022
stage=$(mktemp -d -- "$parent/.gdal-stage.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
mkdir -p -- "$stage"/{bin,lib,share,java}
cp -a -- "$src/share/gdal" "$src/share/proj" "$stage/share/"
# The original Windows copy may have lost Unix executable bits.
for tool in "$src"/bin/{gdal*,ogr*,gnm*}; do
    [[ -f $tool && ${tool##*/} != gdal-config ]] || continue
    install -m 0755 -- "$tool" "$stage/bin/"
done
if [[ -s $src/java/libgdalalljni.so ]]; then
    install -m 0755 -- "$src/java/libgdalalljni.so" "$stage/java/"
fi
# Use the host loader and glibc family. Keep other versioned libraries,
# including the C++ runtime, subject to the target machine's checks.
declare -A by_hash=()
links=0
for file in "$src"/lib/*.so*; do
    name=${file##*/}
    case "$name" in
        ld-linux*|ld-*.so*|libc.so*|libc-*.so*|libdl.so*|libm.so*|libpthread.so*|libresolv.so*|librt.so*|libnss_*.so*|libutil.so*) continue ;;
    esac
    [[ -f $file ]] || die "发现损坏的链接或无效库: $name"
    sum=$(sha256sum < "$file")
    hash=${sum%% *}
    if [[ -n ${by_hash[$hash]:-} ]]; then
        ln -s -- "${by_hash[$hash]}" "$stage/lib/$name"
        links=$((links+1))
    else
        install -m 0644 -- "$file" "$stage/lib/$name"
        by_hash[$hash]=$name
    fi
done
# A dangling or absolute data link would make this copy depend on the build host.
while IFS= read -r -d '' link; do
    dest=$(readlink -f -- "$link") || die "无效数据链接: $link"
    [[ -e $link && $(readlink -- "$link") != /* && $dest == "$stage/"* ]] || die "非便携链接: $link"
done < <(find "$stage/share" -type l -print0)
mv -Tn -- "$stage" "$dst"
[[ ! -d $stage ]] || die "目标创建失败，未覆盖已有文件"
trap - EXIT
printf '[OK] 运行目录 %s\n[OK] 相同库已用 %d 个相对软链接去重\n' "$dst" "$links"
printf '下一步  bash scripts/check.sh %q\n' "$dst"
