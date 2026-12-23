#!/usr/bin/env bash
set -euo pipefail
# Keep the caller's character set for JVM paths, force stable CLI diagnostics only.
die() { printf '[FAIL] %s\n' "$*" >&2; exit 1; }
pass() { printf '[PASS] %s\n' "$*"; }
[[ $# == 1 || ( $# == 3 && $2 == --java ) ]] ||
    die "用法: bash scripts/check.sh <运行目录> [--java <gdal.jar>]"
[[ $(uname -sm) == 'Linux x86_64' ]] || die "需要 Linux x86_64"
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
root=$(cd -- "$1" && pwd -P) || die "找不到运行目录"
run() { bash "$here/run.sh" "$root" "$@"; }
run /bin/true || die "运行目录预检失败"
pass "Linux x86_64 · $root"

# ldd is appropriate only for trusted local binaries.
ldd_path=$(command -v ldd) || die "缺少 ldd"
check_linkage() {
    local report
    report=$(LC_ALL=C run "$ldd_path" "$1" 2>&1) || { printf '%s\n' "$report" >&2; die "ldd 检查失败: $1"; }
    if [[ $report == *'not found'* ]]; then
        printf '%s\n' "$report" | awk '/not found/ && !seen[$0]++' >&2
        die "动态库或符号版本缺失: ${1##*/}，请核对系统版本和依赖"
    fi
    [[ $report == *"libgdal.so.31 => $root/lib/libgdal.so.31 ("* ]] ||
        die "${1##*/} 没有加载指定目录中的 libgdal.so.31"
}
for tool in gdalinfo gdal_create gdaltransform; do
    [[ -x $root/bin/$tool ]] || die "缺少可执行的 bin/$tool"
    check_linkage "$root/bin/$tool"
done
pass "命令行工具动态库解析"
version=$(run "$root/bin/gdalinfo" --version) || die "gdalinfo 启动失败"
[[ $version == 'GDAL 3.5.0,'* ]] || die "预期 GDAL 3.5.0，实际为 $version"
pass "$version"

work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
run "$root/bin/gdal_create" -of GTiff -outsize 2 2 -burn 7 -ot Byte \
    -a_srs EPSG:4326 -a_ullr 0 2 2 0 "$work/test.tif" || die "创建 GeoTIFF 失败"
info=$(LC_ALL=C run "$root/bin/gdalinfo" -mm "$work/test.tif") || die "读取 GeoTIFF 失败"
[[ $info == *'Size is 2, 2'* && $info == *'Computed Min/Max=7.000,7.000'* ]] ||
    die "GeoTIFF 尺寸或像元值不符"
pass "GeoTIFF 写入、重开和像元范围"
xy=$(printf '1 2\n' | LC_ALL=C run "$root/bin/gdaltransform" -s_srs EPSG:4326 -t_srs EPSG:3857) ||
    die "坐标转换失败，检查 proj.db 与 libproj 是否匹配"
awk 'NR==1 && $1>111319.48 && $1<111319.51 && $2>222684.19 && $2<222684.23 {ok=1}
     END {exit !ok}' <<< "$xy" || die "坐标转换结果不符: $xy"
pass "EPSG:4326 → EPSG:3857 · $xy"

if [[ $# == 1 ]]; then
    printf '[SKIP] 未指定 --java，未检查 Java/JNI\n'
    exit 0
fi
jar=$3
[[ -r $jar && -s $jar && $jar != *:* ]] || die "需要可读且路径不含冒号的 gdal.jar"
jni="$root/java/libgdalalljni.so"
[[ -s $jni ]] || die "缺少 java/libgdalalljni.so"
check_linkage "$jni"
for cmd in java javac; do
    command -v "$cmd" >/dev/null || die "找不到 $cmd，请将 JDK 的 bin 目录加入 PATH"
done
javac -encoding UTF-8 -proc:none -cp "$jar" -d "$work" "$here/../examples/java/src/main/java/GdalSmoke.java" ||
    die "示例编译失败，请检查 JDK 和 gdal.jar"
run "$(command -v java)" "-Djava.library.path=$root/java" "-Djava.io.tmpdir=$work" \
    -cp "$work:$jar" GdalSmoke || die "Java 自检失败，请检查 JAR、JNI 和运行库是否匹配"
pass "Java JNI、GeoTIFF 读写和坐标转换"
