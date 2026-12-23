# GDAL 3.5.0 · 发行包验证记录

## 测试范围

| 项目 | V4 包 | V10 包 |
| --- | --- | --- |
| 验证环境 | Ubuntu 16.04.7 LTS x86_64 | Ubuntu 20.04.6 LTS x86_64 |
| 主机补充依赖 | libcurl3、libssl1.0.0、libjbig0、libexpat1 等 | libcurl4、libjbig0 等 |
| GDAL 和 OGR 版本 | 3.5.0 | 3.5.0 |
| 压缩包内文件 SHA-256 校验 | 通过 | 通过 |
| 命令行工具和 JNI 链接依赖 | 通过 | 通过 |
| GeoTIFF 写入、重开和读回 | 通过 | 通过 |
| EPSG:4326 → EPSG:3857 | 通过 | 通过 |
| Java 绑定 3.5.0 与 JDK 13.0.1 | 通过 | 通过 |
| 本次发行包在麒麟桌面实机上复测 | 待验证 | 待验证 |

两个测试环境均关闭网络，先由对应版本的 Ubuntu 归档提供基础运行依赖，再以普通用户将发行包解压到带中文和空格的目录，重复激活两次，检查路径、全部命令行工具和 JNI 库。未混用两套构建。容器验证不能覆盖不同麒麟补丁版本的 ABI、驱动、安装策略和系统配置。

## 如何复测

在解压后的 `gdal` 目录中执行以下命令，JDK 需包含 `javac`。

```bash
sha256sum --quiet -c SHA256SUMS
source ./env.sh
gdalinfo --version
ogrinfo --version
bash check.sh --java
```

命令行测试创建 2×2 单波段 GeoTIFF，重开并检查尺寸与像元范围。Java 用 GTiff 驱动写入 `[3, 7, 11, 19]`，关闭后逐像元比对。两条路径都将经度 1°、纬度 2° 转换为 Web Mercator，结果应接近 `(111319.491, 222684.209)` 米。

## 脚本回归

从 Git 源码根目录执行 `bash tests/test-scripts.sh`，无需 GDAL 即可测试输入保护、重复库去重、目录重定位、临时环境与异常路径。测试使用临时文本样本，不能替代运行库自检。

[部署步骤](deployment.md) · [构建与组件说明](build.md)
