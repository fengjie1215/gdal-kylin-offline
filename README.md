# 银河麒麟桌面 V4 / V10 · GDAL 3.5.0 离线运行包

面向 **x86_64** 的两套预编译运行包，含 GDAL / OGR 命令行工具、原生库、PROJ 坐标数据库和 Java JNI。选对应系统的压缩包，解压后即可配置，无需自行编译 GDAL。

## 下载

| 银河麒麟桌面系统 | GDAL 版本 | Java 绑定 | PROJ / GEOS | 运行包 |
| --- | --- | --- | --- | --- |
| **V4** · x86_64 | **3.5.0** | 3.5.0 | 8.2.1 / 3.5.0 | [下载 V4 · 18.1 MiB](https://github.com/fengjie1215/gdal-kylin-offline/releases/download/v1.0.0/gdal-3.5.0-kylin-v4-x86_64.tar.gz) |
| **V10** · x86_64 | **3.5.0** | 3.5.0 | 6.3.1 / 3.8.0 | [下载 V10 · 16.3 MiB](https://github.com/fengjie1215/gdal-kylin-offline/releases/download/v1.0.0/gdal-3.5.0-kylin-v10-x86_64.tar.gz) |

[SHA-256 校验文件](https://github.com/fengjie1215/gdal-kylin-offline/releases/download/v1.0.0/SHA256SUMS.txt) · [发行说明](https://github.com/fengjie1215/gdal-kylin-offline/releases/tag/v1.0.0) · [第三方依赖源码](https://github.com/fengjie1215/gdal-kylin-offline/releases/download/v1.0.0/third-party-sources-v1.0.0.tar.gz)

**GDAL 版本是 3.5.0**，`v1.0.0` 是本工具包的发行版本。使用时只需下载表中对应的一份运行包。GitHub 的 `Source code` 和 `Code → Download ZIP` 只含项目源码。

## 快速部署

在目标机执行 `uname -m`，应显示 `x86_64`。以下以 V10 为例，在新的空目录中使用 Bash 解压。V4 请将文件名中的 `v10` 改成 `v4`。

```bash
tar -xzf gdal-3.5.0-kylin-v10-x86_64.tar.gz
cd gdal
source ./env.sh
gdalinfo --version
```

预期输出为 `GDAL 3.5.0, released 2022/05/10`。环境变量只对当前终端及其子进程生效。新开终端后重新执行 `source /实际路径/gdal/env.sh`。

```bash
bash check.sh --cli     # 命令行、GeoTIFF 读写、坐标转换
bash check.sh --java    # 同时验证 Java JNI，需要 JDK
```

## 在 Java 项目中使用

压缩包已包含 `java/gdal.jar` 和 `java/libgdalalljni.so`。请自备 x86_64 Linux JDK。离线可直接使用随包 JAR，Maven 项目可使用相同版本的依赖。

```xml
<dependency>
    <groupId>org.gdal</groupId>
    <artifactId>gdal</artifactId>
    <version>3.5.0</version>
</dependency>
```

若应用已打包上述 Java 依赖，在执行 `source ./env.sh` 的终端中启动应用。

```bash
java "-Djava.library.path=$GDAL_HOME/java" -jar my-app.jar
```

[Java 读写示例](examples/java/src/main/java/GdalSmoke.java) · [Maven 示例](examples/java/pom.xml)

## 兼容性与验证

这两套 GDAL 3.5.0 构建源自麒麟桌面 V4、V10 的实际部署。发行版沿用原编译的 GDAL 和 JNI，整理了依赖和路径。运行时仍使用系统的 glibc、libcurl 等基础库，V4 还需 OpenSSL 1.0 系列的匹配 ABI。请先查看[系统依赖和部署步骤](docs/deployment.md)。

发行包已分别在断网的 Ubuntu 16.04 和 20.04 x86_64 兼容环境中通过测试。新包尚未在麒麟实机复测。未验证 ARM、龙芯或其他架构。GDAL 3.5.0 为历史版本，建议在受控环境处理可信数据。

[常见报错](docs/troubleshooting.md) · [构建与组件说明](docs/build.md) · [验证记录](docs/validation.md) · [GDAL 上游项目](https://github.com/OSGeo/gdal/tree/v3.5.0)
