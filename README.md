# 麒麟桌面 V4 / V10 · GDAL 离线部署与 Java 自检

在 x86_64 Linux 上，将已有的 **GDAL 3.5.0** 运行目录整理为独立副本，再以普通用户检查动态库、坐标库和 Java JNI。适合排查「命令行能用，Java 却找不到原生库」或「换一台机器就缺库」的问题。

**下载内容**　仓库提供 Bash 脚本、Java 源码、Maven 示例和中文文档。使用前需要自备可信的 GDAL 运行目录。仓库不含 V4/V10 二进制包、JDK、第三方 JAR 或地图数据。

[部署指南](docs/deployment.md) · [常见报错](docs/troubleshooting.md) · [验证记录](docs/validation.md) · [Java 示例](examples/java/src/main/java/GdalSmoke.java)

## 快速使用

在 Linux 上解压本仓库并进入根目录。准备 Bash 4+、GNU coreutils、findutils、awk、grep 和 ldd。运行目录须支持软链接和程序执行。只使用来源可信的文件。

```text
已有的 GDAL 目录/
├── bin/       gdalinfo、gdal_create、gdaltransform 等
├── lib/       libgdal.so.31、匹配的 PROJ 和其他依赖
├── share/     gdal/ 和 proj/proj.db
└── java/      libgdalalljni.so（仅 Java 自检需要）
```

```bash
# 替换为已解压的输入目录。dst 必须是一个新目录。
src="$HOME/offline/gdal"
dst="$HOME/gdal-runtime"

bash scripts/prepare.sh "$src" "$dst"
bash scripts/check.sh "$dst"
bash scripts/run.sh "$dst" gdalinfo --version
```

如需验证 Java，再把 JDK 的 `java` 和 `javac` 放入 `PATH`，提供与 JNI 匹配的 GDAL JAR。可在断网环境直接编译并运行示例。

```bash
bash scripts/check.sh "$dst" --java "$HOME/offline/gdal.jar"
```

检查失败会返回非零退出码。仅在输出中看到 **`[PASS] Java JNI、GeoTIFF 读写和坐标转换`** 时，才代表 Java 路径已经通过。省略 `--java` 时会明确显示 `[SKIP]`。

## 三个脚本分别做什么

| 入口 | 作用 |
| --- | --- |
| [prepare.sh](scripts/prepare.sh) | 保留输入目录，复制运行文件，跳过部分系统核心库，对内容相同的动态库建立相对软链接。 |
| [check.sh](scripts/check.sh) | 定位缺失依赖，核对 GDAL 版本和加载路径，生成 2×2 GeoTIFF 再读回，校验 EPSG:4326 到 EPSG:3857 的数值结果。 |
| [run.sh](scripts/run.sh) | 仅为指定命令设置动态库和数据搜索路径，不改全局配置。 |

## 验证范围

| GDAL 3.5.0 参考构建 | 依赖区别 | 在断网 Debian 12 x86_64 容器中的结果 |
| --- | --- | --- |
| 麒麟桌面 V4 | PROJ `libproj.so.22` | 整理后通过命令行和 Java 自检 |
| 麒麟桌面 V10 | PROJ `libproj.so.15` | 首次检测发现缺库，补齐兼容依赖后通过同一组自检 |

两份参考构建曾用于对应的麒麟桌面环境。本次脚本在 Debian 容器中验证，尚未在麒麟 V4/V10 实机上复测。其他架构、操作系统补丁级别和 GDAL 版本需要单独验证。更多信息见[测试环境与限制](docs/validation.md)。

已有目录来源不同，实际缺库项也可能不同。请使用对应发行版的依赖，避免把两个构建的库混在一起。GDAL 3.5.0 是历史版本，使用时请评估[上游安全建议](https://gdal.org/en/stable/user/security.html)。
