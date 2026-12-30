# 从旧版电脑教程迁移到 R4S

本项目已停止推荐 Clash Verge Rev，原安装和排查教程已下线。请从[第 4 步 · 用 R4S 软路由上网](https://vps.xiaoxiaodong.ai/guide/4-clients/)继续。已有的 VPS 和订阅可以沿用。

1. [下载 R4S 的两个配套文件](https://vps.xiaoxiaodong.ai/howto/r4s/#r4s-downloads)。用一张可以清空的 TF 卡装好本教程的系统。自己登录，在「恢复配置」上传未解压的 `R4S-setup.tar.gz`。先在家试接，暂时只让自己的电脑连接。设置包仅用于刚装好这套系统的 NanoPi R4S。
2. 在原来的「登录信息」或「订阅和账号」文件里搜索 **OpenClash**。用浏览器打开这一行的完整网址，下载自己的 YAML。在 [OpenClash](https://vps.xiaoxiaodong.ai/howto/openclash/) 点「添加配置 → 上传文件」，选中 YAML，点「添加配置」，再点「切换并启用」。看到「运行中」后，到「系统 → 管理权 → 路由器密码」改好 R4S 的登录密码。请保管好网址和 YAML。
3. 电脑连到 R4S 后面的无线路由器。关闭旧软件的系统代理和 TUN，再[检查出口 IP](https://vps.xiaoxiaodong.ai/guide/5-verify/)。退出电脑上的代理软件，关掉浏览器代理扩展，断开个人 VPN。
4. 打开 [ChatGPT](https://chatgpt.com/)，发一句「你好」。打不开或收不到回复，就在 R4S 后台点「系统 → 重启 → 执行重启」，重启一次软路由。等 OpenClash 显示「运行中」再试。
5. 确认能正常对话后，建议彻底卸载电脑上的 Clash Verge Rev 等个人代理软件，并删除浏览器里的代理扩展。让 R4S 上的 OpenClash 继续运行。

如果出口 IP 正确，检测页仍提示 WebRTC 泄露，请看[现行 WebRTC 排查教程](https://vps.xiaoxiaodong.ai/howto/webrtc-leak/)。
