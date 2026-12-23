# 故障排查

先按出现故障的顺序检查。以下命令从项目根目录运行，`dst` 代表 `prepare.sh` 生成的独立运行目录。

| 现象 | 检查与处理 |
| --- | --- |
| 缺少 `bin/gdalinfo` 或 `share/proj/proj.db` | 确认所选目录直接包含 `bin/`、`lib/`、`share/`。压缩包解开后常会多一层目录。 |
| `Permission denied` | 检查脚本和二进制文件的执行权限，以及所在分区是否以 `noexec` 挂载。在 Linux 本地文件系统运行 `prepare.sh`。 |
| 提示发现系统核心库 | 用 `prepare.sh` 生成独立副本。不要把包里的 `libc.so.6` 或动态加载器复制到系统目录。 |
| `not found` 或 `version ... not found` | 核对发行版、架构、依赖版本与实际搜索路径。先解决第一批缺失项，再复查间接依赖。 |
| `no gdalalljni in java.library.path` | 确认 `java/libgdalalljni.so` 存在，传给 JVM 的目录是 `java/`。在 `run.sh` 中启动，保证底层依赖同样可见。 |
| `NoClassDefFoundError: org/gdal/...` | 检查应用 classpath，包含匹配的 `gdal.jar`。Maven 或可执行 JAR 打包方式需单独核对。 |
| `Cannot find proj.db` 或数据库布局版本错误 | 检查 `share/proj` 是否来自同套 PROJ 构建。不要用其他大版本的数据库替换。 |
| Java 转换结果经纬度顺序相反 | 核对 CRS 轴序。示例显式选用 `OAMS_TRADITIONAL_GIS_ORDER`，输入为经度、纬度。 |
| 中文目录下 Java 启动失败 | 用 `locale charmap` 检查字符集，选择主机已安装的 UTF-8 locale，并确认 JDK 的文件名编码。 |

## 怎样定位间接依赖

只对可信文件执行以下命令。`readelf` 来自 binutils，可查看二进制直接声明的依赖。`ldd` 会显示动态加载器在当前环境中解析的完整依赖链。

```bash
dst="$HOME/gdal-v10"
readelf -d "$dst/lib/libgdal.so.31" | grep NEEDED
bash scripts/run.sh "$dst" ldd "$dst/bin/gdalinfo"
bash scripts/run.sh "$dst" ldd "$dst/java/libgdalalljni.so"
bash scripts/run.sh "$dst" gdalinfo --formats
```

例如，在精简的 Debian 12 测试环境中，V10 参考构建首次检查缺少以下库。

```text
libjpeg.so.8        libssh.so.4       libssl.so.1.1     libcrypto.so.1.1
libldap_r-2.4.so.2  liblber-2.4.so.2  libwebp.so.6      libjbig.so.0
```

补齐后还可能出现 `libgssapi.so.3` 等 Heimdal 依赖。此列表仅描述该测试环境，每台目标机应以实际检查结果为准。优先从目标系统匹配的软件源或离线安装介质获取依赖。不同 SONAME 主版本可能有不同的 ABI，不能通过把新版文件改名或强行做软链接解决。旧版构建仅建议在受控环境中处理可信数据。

## 提交问题

请附系统版本、`uname -m`、是否启用 Java、JDK 版本、失败步骤及已脱敏的报错。复现时优先使用本项目动态生成的四像元样例。请勿上传第三方运行包、业务数据、凭据或完整的主目录路径。
