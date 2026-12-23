# GDAL 3.5.0 离线部署

## 1　按操作系统选择运行包

[下载 V4](https://github.com/fengjie1215/gdal-kylin-offline/releases/download/v1.0.0/gdal-3.5.0-kylin-v4-x86_64.tar.gz) · [下载 V10](https://github.com/fengjie1215/gdal-kylin-offline/releases/download/v1.0.0/gdal-3.5.0-kylin-v10-x86_64.tar.gz) · [下载校验文件](https://github.com/fengjie1215/gdal-kylin-offline/releases/download/v1.0.0/SHA256SUMS.txt)

在目标机检查系统信息。桌面 V4 与 V10 的运行库版本不同，不能合并解压。

```bash
cat /etc/os-release
uname -m
getconf GNU_LIBC_VERSION
```

两个包均面向 x86_64 Linux。请使用支持软链接、允许执行程序的文件系统，准备 Bash 4+、GNU coreutils、ldd 和 awk。只使用命令行工具时无需安装 Java。

| 目标 | 需要宿主系统提供的库（除通用依赖外） |
| --- | --- |
| V4 | `libcrypto.so.1.0.0`、`libssl.so.1.0.0`、`libexpat.so.1`、`libpcre.so.3` |
| V10 | `libzstd.so.1` |

通用依赖包括 glibc、libstdc++、libgcc、zlib、liblzma、`libcurl.so.4`、`libjbig.so.0` 及其间接依赖。离线机器若缺库，请先从相同发行版和补丁级别的安装介质准备对应系统包。不同发行版可能使用不同的软件包名。

## 2　校验、解压与激活

将一个运行包和 `SHA256SUMS.txt` 放入同一个新目录。以下命令只检查所选的那个文件。V4 请改第一行文件名。

```bash
pkg=gdal-3.5.0-kylin-v10-x86_64.tar.gz
awk -v file="$pkg" '$2 == file' SHA256SUMS.txt | sha256sum -c -
```

确认显示 `OK` 后继续。请避免在 Windows 中先行解压，以保留 Linux 可执行权限和软链接。

```bash
tar -xzf "$pkg"
cd gdal
sha256sum -c SHA256SUMS --quiet
source ./env.sh
gdalinfo --version
ogrinfo --version
bash check.sh --cli
```

`env.sh` 根据脚本自身路径设置 `GDAL_HOME`、`PATH`、`LD_LIBRARY_PATH`、`GDAL_DATA`、`PROJ_LIB`、`PROJ_DATA`，并设置 `PROJ_NETWORK=OFF`。它不会修改全局配置。无需 sudo。要切换版本请使用新终端，避免残留搜索路径。

若只想为一个命令设置环境，可在解压目录中执行 `bash scripts/run.sh "$PWD" gdalinfo --version`。该方式单独设置子进程的动态库路径，保留操作系统的默认库搜索位置。

## 3　验证 Java JNI

使用 x86_64 Linux JDK，将 `java` 和 `javac` 所在目录加到 PATH。发行包自带配套 Java 绑定，验证过程可断网执行。

```bash
java -version
javac -version
bash check.sh --java
```

仅执行 `bash check.sh` 时，脚本会根据是否有完整 JDK 自动选择。看到 `[SKIP]` 表示没有验证 Java。显式传入 `--java` 时，缺少 JDK 将导致失败。

对于未将 GDAL 依赖打进应用 JAR 的普通类路径项目，替换下方应用路径和主类。

```bash
java "-Djava.library.path=$GDAL_HOME/java" \
     -cp "$GDAL_HOME/java/gdal.jar:/path/to/my-app.jar" com.example.Main
```

已通过 Maven 引入 `org.gdal:gdal:3.5.0` 的可执行 JAR 通常只需指定原生库目录，见[项目首页](../README.md)。JAR、JNI 和 GDAL 应配套使用。

## 4　核对实际业务需要的驱动

```bash
gdalinfo --formats
ogrinfo --formats
```

自检只覆盖基础功能。需要特殊区域坐标转换时请自行准备授权明确且与该 PROJ 版本兼容的网格。网络、数据库和其他插件需按需另测。出现缺库、找不到坐标库等情况时请查看[故障排查](troubleshooting.md)。
