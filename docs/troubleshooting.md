# 故障排查

以下命令针对 GDAL 3.5.0 预编译包。解压后进入 `gdal` 目录，使用 Bash 执行 `source ./env.sh`。

| 现象 | 检查与处理 |
| --- | --- |
| 缺少 `bin/gdalinfo` 或 `share/proj/proj.db` | 确认所选目录直接包含 `bin/`、`lib/`、`share/`。压缩包解开后常会多一层目录。 |
| `Permission denied` | 检查脚本和二进制文件的执行权限，以及所在分区是否以 `noexec` 挂载。建议直接在 Linux 本地文件系统用 `tar -xzf` 重新解压。 |
| 提示发现系统核心库 | 请先核对压缩包校验值并解压到新目录。不要把包里的 `libc.so.6` 或动态加载器复制到系统目录。 |
| `not found` 或 `version ... not found` | 核对发行版、架构、依赖版本与实际搜索路径。先解决第一批缺失项，再复查间接依赖。 |
| `no gdalalljni in java.library.path` | 确认 `java/libgdalalljni.so` 存在，传给 JVM 的目录是 `java/`。启动前执行 `source ./env.sh`，保证底层依赖同样可见。 |
| `NoClassDefFoundError: org/gdal/...` | 检查应用 classpath，包含匹配的 `gdal.jar`。Maven 或可执行 JAR 打包方式需单独核对。 |
| `Cannot find proj.db` 或数据库布局版本错误 | 检查 `share/proj` 是否来自同套 PROJ 构建。不要用其他大版本的数据库替换。 |
| Java 转换结果经纬度顺序相反 | 核对 CRS 轴序。示例显式选用 `OAMS_TRADITIONAL_GIS_ORDER`，输入为经度、纬度。 |
| 中文目录下 Java 启动失败 | 用 `locale charmap` 检查字符集，选择主机已安装的 UTF-8 locale，并确认 JDK 的文件名编码。 |

## 怎样定位间接依赖

只对可信文件执行以下命令。`readelf` 来自 binutils，可查看二进制直接声明的依赖。`ldd` 会显示动态加载器在当前环境中解析的完整依赖链。

```bash
dst="$PWD"
readelf -d "$dst/lib/libgdal.so.31" | grep NEEDED
bash scripts/run.sh "$dst" ldd "$dst/bin/gdalinfo"
bash scripts/run.sh "$dst" ldd "$dst/java/libgdalalljni.so"
bash scripts/run.sh "$dst" gdalinfo --formats
```

若提示 `libcurl.so.4` 或 `libjbig.so.0` 缺失，请从目标系统软件源或安装介质准备对应的运行库。V4 还需检查 `libcrypto.so.1.0.0` 和 `libssl.so.1.0.0`。每次补齐后都要再执行检查，动态加载器可能继续报出下一级依赖。

不要将新版文件直接改名或强行链接为旧版库。不同 SONAME 主版本可能使用不同 ABI。历史版本请在受控环境中处理可信数据。

## 提交问题

请附系统版本、`uname -m`、是否启用 Java、JDK 版本、失败步骤及已脱敏的报错。复现时优先使用本项目动态生成的四像元样例。请勿上传第三方运行包、业务数据、凭据或完整的主目录路径。
