# GDAL 3.5.0 构建与组件说明

两套原生构建分别用于银河麒麟桌面 V4 和 V10 的 x86_64 环境。均取自 GDAL 3.5.0，核心库 SONAME 是 `libgdal.so.31`。历史构建没有完整的编译日志，以下列出可从成品和依赖清单核实的信息。

| 组件 | V4 | V10 |
| --- | --- | --- |
| 核心、命令行、JNI | GDAL 3.5.0 | GDAL 3.5.0 |
| Java 类库 | org.gdal:gdal:3.5.0 | org.gdal:gdal:3.5.0 |
| PROJ | 8.2.1，libproj.so.22 | 6.3.1，libproj.so.15 |
| 坐标数据库 | EPSG v10.041 | EPSG v9.8.6 |
| GEOS | 3.5.0 | 3.8.0 |
| MySQL 客户端 | 5.7.33，libmysqlclient.so.20 | 未链接 |

## 发行整理

1. 沿用原有 GDAL 动态库、25 个 GDAL / OGR / GNM 工具和 JNI 构建。移除 V4 PROJ 调试信息，对部分二进制文件的绝对编译路径做等长匿名化处理。
2. 保留各自的 PROJ 运行库、坐标数据库、SQLite 和 GDAL 公共数据。省略额外区域网格、系统加载器、glibc、静态库及带固定前缀的开发配置。使用相对软链接处理库名。
3. 为便于核对来源，GEOS、TIFF、JPEG，以及 V4 的 MySQL 客户端、PNG 和 V10 的 WebP 使用 Ubuntu 对应系列的可追溯二进制。每个包内的 `licenses/NOTICE.txt` 列出原始软件包名和校验值。JAR 已与 Maven Central 上的 3.5.0 构件校验信息比对。
4. 增加环境脚本、自检、Java 示例、许可说明和校验文件。以常规用户权限从压缩包重新解压验证，结果见[验证记录](validation.md)。

## 来源与许可

- [GDAL 3.5.0 源码](https://github.com/OSGeo/gdal/tree/v3.5.0) · [GDAL 许可说明](https://gdal.org/en/stable/license.html) · [Java 绑定](https://gdal.org/en/stable/api/java/index.html)
- [PROJ 8.2.1](https://github.com/OSGeo/PROJ/tree/8.2.1) · [PROJ 6.3.1](https://github.com/OSGeo/PROJ/tree/6.3.1) · [EPSG 使用条款](https://epsg.org/terms-of-use.html)
- [GEOS](https://libgeos.org/) 采用 LGPL。V4 的 MySQL C 客户端适用 GPLv2 及 [Universal FOSS Exception](https://oss.oracle.com/licenses/universal-foss-exception/)。发行包提供可替换的共享库、各自的版权与许可文本。
- [下载 GEOS 和 MySQL 客户端对应源码及构建补丁](https://github.com/fengjie1215/gdal-kylin-offline/releases/download/v1.0.0/third-party-sources-v1.0.0.tar.gz)。解压后按目录中的 README 选取相应 `.dsc` 和源码文件，再用 `dpkg-source -x` 解包。无需这些源码即可使用运行包。

各组件保留自己的许可和声明。此项目为社区整理的历史构建，不代表上游或系统厂商的官方发行。请参考 [GDAL 安全指南](https://gdal.org/en/stable/user/security.html)评估输入数据和运行环境。
