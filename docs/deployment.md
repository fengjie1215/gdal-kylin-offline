# 在麒麟桌面环境准备 GDAL 3.5.0

三个脚本均在目标 Linux 主机上用 Bash 执行。以下示例从本仓库根目录开始。使用普通用户和可信的构建产物。不要对陌生二进制文件运行 `ldd` 或自检。

## 1　选择和检查输入

先确认操作系统、补丁级别与 CPU 架构，在测试记录中注明输出。

```bash
cat /etc/os-release
uname -m
getconf GNU_LIBC_VERSION
```

参考布局为 `bin/`、`lib/`、`share/gdal/`、`share/proj/proj.db` 和可选的 `java/libgdalalljni.so`。只解压可信的压缩包，使用发布方提供的校验和核对文件。建议解压到新目录，避免合并两个版本的文件。

| 参考构建 | 输入目录示例 | GDAL 需要的 PROJ 动态库 | GEOS |
| --- | --- | --- | --- |
| 桌面 V4 x86_64 | `$HOME/offline/gdal` | `libproj.so.22` | 3.5.0 |
| 桌面 V10 x86_64 | `$HOME/offline/gdal-offline` | `libproj.so.15` | 3.8.0 |

这是两份具体构建的依赖记录。即使版本号都是 3.5.0，驱动集合、链接的库和数据库格式也可能不同。自行构建时可用 `readelf -d lib/libgdal.so.31` 查看 `NEEDED` 条目，并用 `gdalinfo --formats` 核对驱动。

## 2　生成用户目录副本

```bash
# 按实际目录选择其中一组。输出目录必须尚不存在。
src="$HOME/offline/gdal"
dst="$HOME/gdal-v4"

# V10 可改用以下两行
# src="$HOME/offline/gdal-offline"
# dst="$HOME/gdal-v10"

bash scripts/prepare.sh "$src" "$dst"
bash scripts/check.sh "$dst"
```

`prepare.sh` 从输入目录复制 GDAL、OGR 和 GNM 工具，恢复可执行位，复制数据目录和可用的 JNI 库。它跳过开发文件、带固定前缀的 `gdal-config` 和若干系统核心库，用 SHA-256 比较动态库内容，仅在内容相同时用相对软链接共享一份文件。运行目录应放在允许执行和创建软链接的 Linux 文件系统上。

脚本使用与输出目录同级的临时目录完成整理。目标已存在时会退出。升级可使用新目录，测试通过后再切换应用的运行路径。保留已知可用的版本，回退时把启动命令的目录参数改回去。

## 3　从应用启动

```bash
bash scripts/run.sh "$dst" gdalinfo --version
bash scripts/run.sh "$dst" ogrinfo --formats
bash scripts/run.sh "$dst" gdalinfo "$HOME/data/example.tif"
```

`run.sh` 把 `bin` 放在命令搜索路径最前面，并把子进程的 `LD_LIBRARY_PATH` 设为运行目录内的 `lib` 和 `java`。系统默认库搜索路径仍然生效。`GDAL_DATA` 指向 `share/gdal`，`PROJ_LIB`、`PROJ_DATA` 指向 `share/proj`，`PROJ_NETWORK=OFF` 关闭支持此选项的 PROJ 版本的在线网格获取。GDAL 自身仍可能通过某些驱动发起网络请求，严格隔离请使用系统的网络策略。

脚本不写入 `/etc/profile` 或 `/usr/lib`。不要 `source` 这些脚本。依赖其他自定义库路径的应用，应先在隔离环境验证搜索顺序。

### Java 离线自检

准备 Linux x86_64 JDK 和与 JNI 匹配的 GDAL Java 绑定。若有同一次构建生成的 `gdal.jar`，优先使用它。测试使用的 Maven 坐标是 `org.gdal:gdal:3.5.0`。JAR 不包含 Linux 原生库。

```bash
# 修改为本机实际路径
export JAVA_HOME="$HOME/jdk"
export PATH="$JAVA_HOME/bin:$PATH"
jar="$HOME/offline/gdal.jar"
bash scripts/check.sh "$dst" --java "$jar"
```

脚本会直接用 `javac` 编译 [GdalSmoke.java](../examples/java/src/main/java/GdalSmoke.java)，整个测试无需联网或 Maven。使用 [示例 POM](../examples/java/pom.xml) 时，如需离线执行 `mvn -o -f examples/java/pom.xml compile`，须事先缓存 Maven 插件及依赖。

已有应用若已将 GDAL Java 依赖打进可执行 JAR，可使用以下方式启动。普通类路径应用还需把 GDAL JAR 加入 `-cp`。

```bash
bash scripts/run.sh "$dst" java "-Djava.library.path=$dst/java" -jar my-app.jar
```

## 4　收集验证信息

建议在目标机记录系统小版本、JDK、运行库来源、所用命令和退出码。对外分享日志时请去掉用户名、主机名和内部路径。使用应用需要的真实驱动追加小范围测试，特别是栅格格式、数据库连接和坐标网格。不要上传业务数据。

- [GDAL Java 绑定](https://gdal.org/en/stable/api/java/index.html)
- [GDAL 源码与下载](https://gdal.org/en/stable/download.html)
- [PROJ 环境变量](https://proj.org/en/stable/usage/environmentvars.html)
- [GDAL 安全注意事项](https://gdal.org/en/stable/user/security.html)
