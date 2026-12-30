# 从旧版电脑教程迁移到 R4S

本项目已停止推荐 Clash Verge Rev，原安装和排查教程已下线。请从[第 4 步 · 用 R4S 软路由上网](https://vps.xiaoxiaodong.ai/guide/4-clients/)继续。已有的 VPS 和订阅可以沿用。

1. [下载 R4S 的两个配套文件](https://vps.xiaoxiaodong.ai/howto/r4s/#r4s-downloads)。保留旧卡，用空卡装好本教程的系统。改好密码后，在「恢复备份」上传未解压的 `R4S-setup.tar.gz`，再接入家里的网络。设置包仅用于刚装好这套系统的 NanoPi R4S。
2. 在原来的「登录信息」或「订阅和账号」文件里搜索 **OpenClash**。复制这一行的完整网址，在 [OpenClash](https://vps.xiaoxiaodong.ai/howto/openclash/) 里更新订阅、选用配置并启动服务。请保管好网址和 YAML。
3. 电脑接 R4S 的 LAN 口，或连到它后面的无线路由器。关闭旧软件的系统代理和 TUN，再[检查出口 IP](https://vps.xiaoxiaodong.ai/guide/5-verify/)。确认出口是自己的 VPS 后，就可以关闭旧软件的开机自启。

如果出口 IP 正确，检测页仍提示 WebRTC 泄露，请看[现行 WebRTC 排查教程](https://vps.xiaoxiaodong.ai/howto/webrtc-leak/)。
