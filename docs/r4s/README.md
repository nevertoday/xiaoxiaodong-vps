# R4S 配套文件

这版面向 NanoPi R4S 和 Kwrt 25.12.7，内部修订号为 `12.23.2026`。原始固件保留在本机。个人备份含机器身份、密码和授权信息，请勿提交到仓库、上传到 Release 或发到 Issue。

## 在本机打包

使用 Python 3.11 或更新版本。输出路径指向仓库外一个尚不存在的文件夹。

```sh
python3 docs/r4s/prepare.py "$FIRMWARE" "$PRIVATE_BACKUP" "$HOME/Downloads/r4s-release"
cd "$HOME/Downloads/r4s-release"
shasum -a 256 -c SHA256SUMS.txt
unzip -p R4S.zip R4S.img | shasum -a 256
tar -tzf R4S-setup.tar.gz
```

- `R4S.zip` 只含 `R4S.img`。打包脚本检查输入文件和解压后镜像的 SHA-256，保留原始磁盘内容。ZIP 用于写卡。
- `R4S-setup.tar.gz` 含 32 个已核对的 OpenClash 文件和本目录的 `99-r4s-setup`。资源集合按相对路径和文件摘要锁定。若校验失败，请重新检查来源、架构、文件清单和敏感内容。
- `SHA256SUMS.txt` 记录两个下载文件的摘要。发版时只上传这三个文件，核对 GitHub 返回的摘要，并更新站点下载组件中的版本和大小。

## 恢复方式

LuCI 恢复时会先写入内核、规则和数据文件，再重启。重启时 Kwrt 执行一次性设置脚本。脚本核对机型和版本，跳过已启用 OpenClash、有订阅或已有配置路径的设备。这项检查不能撤销重启前已经写入的文件，所以设置包仅供新装设备使用。

脚本使用本机现有的身份与认证配置。它设置 IPv4、MosDNS、OpenClash 的规则模式、Fake-IP 和数据库更新，保持 OpenClash 关闭。用户在 OpenClash 上传自己的 YAML 文件，点「切换并启用」，再确认状态为「运行中」。

## 实机复核

使用备用卡，WAN 断开。验证默认地址、导入设置、重启及使用原密码重新登录。检查 MosDNS 运行、OpenClash 停止、内核版本可见。在自己管理的网络里接上 WAN，仅连接测试电脑。确认能上网后，上传自己的 YAML 并启用 OpenClash。看到「运行中」后，到「系统 → 管理权 → 路由器密码」改好 R4S 的登录密码。验证新密码可用，检查节点和出口。记录实际结果后再调整教程中的实测状态。
