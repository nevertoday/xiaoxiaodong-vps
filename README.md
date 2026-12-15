# 小小东 VPS

**中文** · [English](./README.en.md) · [한국어](./README.ko.md) · [日本語](./README.ja.md) · [العربية](./README.ar.md) · [Español](./README.es.md) · [Français](./README.fr.md) · [Русский](./README.ru.md) · [Deutsch](./README.de.md) · [Português](./README.pt.md)

出差到上网不方便的国家，也能正常用常用的网站和 AI 工具。

<a href="https://vps.xiaoxiaodong.ai/"><picture><source media="(prefers-color-scheme: dark) and (max-width: 600px)" srcset="docs/readme/button-zh-narrow-dark.svg"><source media="(max-width: 600px)" srcset="docs/readme/button-zh-narrow-light.svg"><source media="(prefers-color-scheme: dark)" srcset="docs/readme/button-zh-dark.svg"><img src="docs/readme/button-zh-light.svg" width="100%" alt="跟着教程学，搭好还要验好 · 开始学习 · vps.xiaoxiaodong.ai"></picture></a>

**图文教程网站：<https://vps.xiaoxiaodong.ai>**（从买服务器到用上，一步一步讲；还有 How-to、名词解释和常见问题。打不开时用备用地址 <https://nevertoday.github.io/xiaoxiaodong-vps/>。英文版：<https://vps.xiaoxiaodong.ai/en/>）

做法很简单：在自己电脑上装好 Codex，买一台海外服务器，让 Codex 按这套方案远程配好，手机和电脑导入订阅就能用。**服务器上你什么都不用装，也不用登录它。** 线路只给你自己用，不和陌生人共享。

## 配好之后你有什么

- **一条自己的线路**：电脑、手机、路由器都能用。有主、备两个节点，一个连不上自动换另一个。
- **导入就能用**：常用网站和 AI 工具的分流规则已经配好，国内网站自动直连，不用自己写规则。
- **CLIProxyAPI**：自己的 API 接口和管理后台，会自动更新到最新版。
  - ⚠️ **不要把 Claude 账号接进 CLIProxyAPI 使用**：Anthropic 的政策不允许这样用。ChatGPT 之类的 OpenAI 官方表示可以，我个人很喜欢用它来做图。
- **安全**：服务器只能用你电脑上的密钥登录；用正规 HTTPS 证书，打开不会报"不安全"。
- **基本不用管**：证书、规则、CLIProxyAPI 自动更新，配置每天自动备份。

## 四步用起来

### 1. 在电脑上装 Codex

Codex 是 OpenAI 出的 AI 应用，用 ChatGPT 付费账号登录。装在**你自己的电脑上**，不是服务器上。

- **新手**：装桌面版。Windows 在「Microsoft Store」（微软商店）搜 **Codex** 安装；Mac 到 [Codex 官网](https://openai.com/codex/) 下载。打开后用 ChatGPT 账号登录。
- **老手**：用命令行版 [Codex](https://github.com/openai/codex)。已经装好的，在终端里运行 `codex`，直接对话就行。

没有 ChatGPT 账号也能做，[教程网站](https://vps.xiaoxiaodong.ai/guide/3-deploy/) 第 3 步有「自己照着敲」的路线。

### 2. 买一台服务器

**首选 DMIT，它刚补货。** 我自己一直在用，强烈建议先买它；只有它又缺货了，再买搬瓦工。

推荐这两家，是我**真金白银砸出来的经验、头破血流换来的教训**：线路都针对国内做了优化，而且稳定到让我成了铁粉。

**[购买 DMIT 洛杉矶 TINY（首选）](https://www.dmit.io/aff.php?aff=23544&pid=253)**

为什么首选它：

- **便宜**：每月 **11.90 美元**，比搬瓦工便宜得多。
- **流量够用、还能加**：每月 1T 流量（上传下载一起算），个人日常够了；不够用可以在后台自己加购流量。
- **超了不断网**：流量用完不会停机，只是限速，网还在。
- **IP 出问题能换**：IP 被墙了可以申请换，见 [IP 被墙了怎么办](https://vps.xiaoxiaodong.ai/howto/ip-blocked/)。
- **线路好**：走 DMIT 最好的 Premium 线路（CN2 GIA），洛杉矶机房，2G 内存。

DMIT 补货不固定，经常一上架就卖完。**点进去能下单，就别犹豫。**

DMIT 又缺货了，就买**搬瓦工**：**[购买搬瓦工 BandwagonHost](https://bandwagonhost.com/aff.php?aff=83651&a=add&pid=88&billingcycle=quarterly&configoption%5B17%5D=55)**。这个套餐每月 2T 流量、2G 内存，洛杉矶 CN2 GIA 机房。原来推荐的 ~~[1T 套餐](https://bandwagonhost.com/aff.php?aff=83651&a=add&pid=87&billingcycle=quarterly&configoption%5B17%5D=55)~~ 现在缺货，点进去买不了。

**为什么只推荐这两家？** DMIT 和搬瓦工是我反复测试后留下来的两家，也是现在唯一放心推荐的。别家的服务器很多看着不错，用起来坑不少：平时还行，一到特殊时期就扛不住，掉线、连不上，连 AI 服务时还可能牵连账号。我在这些坑里折腾过很多次，实在折腾怕了，所以建议你直接在这里买，别再走一遍我走过的弯路。

> 这些都是我的邀请链接，通过它们购买我可能获得佣金，这部分收入我会用于慈善相关工作。价格和库存以官网为准。

系统：DMIT 下单页的 VM Template 选 **Debian 13**（它没有 Ubuntu 24.04）；搬瓦工下单时选不了，开通后在 KiwiVM 后台重装成 **Ubuntu 24.04**（[怎么换](https://vps.xiaoxiaodong.ai/guide/2-buy-server/#把系统换成-ubuntu)），重装后用新的 root 密码。然后在后台记下三样东西：**服务器 IP、root 密码（或密钥文件）、SSH 端口**。买的是搬瓦工的话，再记下 **VEID 和 API Key**（在 KiwiVM 左侧菜单的「API」页，[怎么找](https://vps.xiaoxiaodong.ai/howto/traffic-and-ip/)），客户端显示的流量就和后台一致。

买完不用登录服务器，也不用在上面装任何东西，下一步交给 Codex。

### 3. 让 Codex 配置

打开第 1 步装好的 Codex（其他能在电脑上执行命令的 AI 工具也行）。复制下面这段话，填好后发给它：

```text
请按「小小东 VPS」方案配置我新买的服务器。

方案地址：https://github.com/nevertoday/xiaoxiaodong-vps
请先把这个项目下载到本机，完整阅读 skills/xiaoxiaodong-vps/SKILL.md，
严格按里面的步骤和规则，用项目里的脚本完成部署和验收。
如果你不能在我的电脑上执行命令，请直接告诉我，不要让我一条条手动敲命令。

我的服务器：
- IP：
- 登录方式：初始密码（请让我自己输入，不要让我发在聊天里）
- SSH 用户名和端口：默认
- 以后想用这个名字登录：bwg
- 搬瓦工 VEID 和 API Key（用来读官方流量，不是搬瓦工就删掉这行）：
```

要改的地方：

- **IP**：填后台看到的服务器 IP。
- **登录方式**：如果服务商给的是密钥文件，改成 `密钥文件：文件路径`（zip 也行）。
- **名字**：`bwg` 换成你想要的名字，以后输入 `ssh 这个名字` 就能登录服务器。
- **搬瓦工**：最后一行填 VEID 和 API Key。客户端里的流量额度、已用量、重置日直接读搬瓦工后台，1T、2T 套餐都对得上。**不是搬瓦工的，删掉这一行**，默认按每月 1000G 显示。

用户名和端口不是 root / 22 的，把"默认"改成实际值。

接下来等 AI 跑完，一般十几分钟。中间电脑上会弹出一个密码框，在里面输入一次服务器密码，**密码不要发在聊天里**。配好后服务器会关掉密码登录，以后只能从你这台电脑登录。

AI 下载不了项目时，手动[下载 ZIP](https://github.com/nevertoday/xiaoxiaodong-vps/archive/refs/heads/main.zip) 解压，然后在那段话里加一句"项目已经在：文件夹路径"。

完成后，桌面上会多一个文件 `我的服务器-你的名字-订阅和账号.md`，里面有：

- 电脑和路由器用的 **Clash 订阅地址**、iPhone 用的 **Shadowrocket 订阅地址**；
- 3x-ui 面板的地址、账号、密码；
- CLIProxyAPI 管理后台地址、登录 Key、API 地址和 API Key。

<details>
<summary>经常配服务器？可以装成 skill，以后一句话调用</summary>

在终端执行一次：

```bash
git clone https://github.com/nevertoday/xiaoxiaodong-vps.git
mkdir -p ~/.claude/skills ~/.codex/skills
cp -R xiaoxiaodong-vps/skills/xiaoxiaodong-vps ~/.claude/skills/
cp -R xiaoxiaodong-vps/skills/xiaoxiaodong-vps ~/.codex/skills/
cp -R xiaoxiaodong-vps/skills/xiaoxiaodong-computer ~/.claude/skills/
cp -R xiaoxiaodong-vps/skills/xiaoxiaodong-computer ~/.codex/skills/
```

以后对 AI 说"用 xiaoxiaodong-vps 帮我配置新买的服务器"就行，它会自己问你要服务器信息。想把电脑调到检测站 100 分，就说"用 xiaoxiaodong-computer 帮我把电脑调到 100 分"（测试中）。

</details>

### 4. 导入订阅

- **电脑（首推 Clash Verge Rev）**：安装 [Clash Verge Rev](https://github.com/clash-verge-rev/clash-verge-rev/releases)，导入 Clash 订阅地址，选 **规则模式**，打开 **虚拟网卡模式**（TUN，第一次会提示安装服务，按提示装上）。只开系统代理时，浏览器的 WebRTC 会暴露你的真实 IP，详见 [WebRTC 泄露修复手册](./docs/Clash-Verge-WebRTC泄露修复手册.md)（可以直接交给 AI 助手照做）。
- **iPhone**：在 Shadowrocket 里导入 Shadowrocket 订阅地址。
- **软路由（OpenClash）**：同一个 Clash 订阅地址就能用，家里所有设备都走这条线路。在「配置订阅」里添加地址（别上传 yaml 文件，否则看不到流量用量，规则也不会自动更新），关闭「在线订阅转换」，内核选 Meta。
- **已经在用 v2rayN（Windows / Mac / Linux）**：也能用，但只是备选。导入「Shadowrocket（iPhone）」那一行的订阅地址（不是 Clash 那一行），路由选「绕过大陆」，打开 TUN 防 WebRTC 泄露。这个订阅只有节点，没有 AI 分流、微信直连这些规则，所以电脑上仍然首推 Clash Verge Rev。详见 [v2rayN 教程](https://vps.xiaoxiaodong.ai/howto/v2rayn/)。

导入后打开小小东网络自检 <https://check.xiaoxiaodong.ai/>，十几秒查完你的网络像不像一个洛杉矶本地用户，满分 100 分。最要紧的是没有泄露：「DNS 没有泄露，且能查到 IP」「WebRTC 没有泄露，且能查到 IP」两项都拿到分（WebRTC 电脑上看）。

<p align="center"><a href="https://check.xiaoxiaodong.ai/"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/check-zh-dark.svg"><img src="docs/readme/check-zh-light.svg" width="480" alt="测到 100 分再用 · check.xiaoxiaodong.ai"></picture></a></p>

**没到 100 分，又不想自己改？（测试中）** 电脑上装了 Codex 的话，把下面这段话发给它。它会先检查，把要改的地方列给你，你同意后再动手：时区、浏览器第一语言、系统 IPv6 由它来改；Clash Verge 的开关和定位由你自己点，它告诉你点哪里；最后在检测站确认得分。Clash Verge 要先自己装好、导入订阅。

```text
请按「小小东 VPS」方案，把我这台电脑调到小小东网络自检 100 分。

方案地址：https://github.com/nevertoday/xiaoxiaodong-vps
请先把这个项目下载到本机，完整阅读 skills/xiaoxiaodong-computer/SKILL.md，
严格按里面的步骤和规则，用项目里的脚本检查和修改。
改任何设置之前，先把要改的清单告诉我，等我同意。
如果你不能在我的电脑上执行命令，请直接告诉我，不要让我一条条手动敲命令。
```

更详细的设置见 [客户端与使用建议](./docs/客户端与使用建议.md)。

## 出差前的建议

- **出发前配好，并测试一遍**。到了网络受限的地方，下载项目、打开 AI 工具都可能变困难。
- 手机和电脑都装好客户端、导入订阅，确认两个节点都能连。
- 同一台服务器，换个地方、换家运营商，速度可能不一样，这很正常。哪里连不上，先换个网络试试（酒店 Wi-Fi、手机流量、换运营商）；都不行的话，多半是这个 IP 在当地被限制了，找服务商换个新 IP 就好。
- 线路只给自己和家人用，不要分享给别人。

## 以后要检查服务器

把下面这段发给 AI（`bwg` 换成你的名字）：

```text
请按「小小东 VPS」方案检查我的服务器：ssh bwg

方案地址：https://github.com/nevertoday/xiaoxiaodong-vps
请下载项目，阅读 skills/xiaoxiaodong-vps/SKILL.md 的"以后的复核和维护"部分，
先只做检查，把没通过的项目和原因告诉我，我同意后再修。
不要在聊天里显示密码、订阅地址或 Key。
```

遇到问题先看 [常见问题](./skills/xiaoxiaodong-vps/references/troubleshooting.md)。想了解每个设计的原因，看 [方案详解](./skills/xiaoxiaodong-vps/references/design.md)。

## 反馈与建议

对项目有建议，或者发现哪里没写清楚、照做不成功，欢迎到 [GitHub 提 Issue](https://github.com/nevertoday/xiaoxiaodong-vps/issues)，也可以[在 X 上私信我](https://x.com/xiaoxiaodong)（@xiaoxiaodong），或者加我（小小东）的微信反馈，我会补进教程。

<img src="https://vip.xiaoxiaodong.ai/site-assets/wechat-qr.png" width="160" alt="小小东的微信二维码">

## 隐私

- 项目里没有任何真实服务器的信息。
- 每台服务器的密码、密钥、订阅地址、Key 都是部署时新生成的，只保存在服务器和你自己的电脑上，AI 不会在聊天里显示。
- 登录信息文件、订阅地址和 Key 不要发群、截图或上传。
- 发现安全问题请看 [SECURITY.md](./SECURITY.md)。

## License

[MIT](./LICENSE)
