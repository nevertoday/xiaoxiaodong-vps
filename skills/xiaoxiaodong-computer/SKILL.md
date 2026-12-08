---
name: xiaoxiaodong-computer
description: 按小小东网络自检（check.xiaoxiaodong.ai）的洛杉矶人设清单，检查并设置用户自己的 Mac 或 Windows 电脑：Clash Verge 虚拟网卡模式、IPv6 和 DNS 覆写开关，其他代理软件，系统 IPv6，时区改成洛杉矶，浏览器第一语言改成英语，关闭定位，最后在检测站拿到 100 分。服务器和订阅已经由 xiaoxiaodong-vps 配好，这里只动电脑。Use when the user runs /xiaoxiaodong-computer or $xiaoxiaodong-computer, or asks to 把电脑调到 100 分、检测站没满分帮我改、DNS 泄露 / WebRTC 泄露帮我修、时区改洛杉矶、浏览器语言改英语、关定位、IPv6 关掉、电脑设置成洛杉矶本地用户.
---

# 小小东电脑设置

用户的服务器和订阅已经配好，也装了 Clash Verge Rev。你帮他把**这台电脑**设置到小小东网络自检 100 分。能用命令改的由脚本改，只能在界面上点的，你一步一步告诉他点哪里，点完用脚本复查。

## 语言

用户用什么语言和你说话，你就全程用那种语言交流。脚本输出是英文，你转述给用户；本文件里「」中的按钮名是中文界面的写法，用户界面是别的语言时，按那种语言找对应的按钮。

## 必须遵守

1. **只动这台电脑。** 不登录服务器，不改订阅和其中的规则，不碰 `~/.ssh`。
2. **不打开、不显示 Clash Verge 的配置文件和订阅。** 里面有节点密码。脚本只读几个开关的值，你不要自己 `cat`、`type`、`Get-Content` 这些文件，也不要让用户贴订阅链接。
3. **改之前先说清楚、等用户说「好」。** 第二步把要改的清单一次列给用户，一次确认就行，不要每一项都追问。清单之外的改动另外再问。
4. **这些一律不做：** 禁用或限制浏览器的 WebRTC（扩展、`about:config`、`chrome://flags` 都不碰）；打开 Clash 的「IPv6」开关；打开「DNS 覆写」；改用「全局」模式代替修复；让用户装别的代理、VPN、加速器；劝用户打开定位。
5. **别的代理软件**（脚本报 `other-proxy`）：请用户退出它们，不要卸载，用户自己要求卸载时再帮他卸。你可能正是靠那个软件连上网的：先做完第三步，确认 Clash Verge 开着、虚拟网卡模式已经打开，再请用户退出别的代理，并提前说一句「退出后我可能断开几秒，断了就在对话里说『继续』」。**公司 VPN、Tailscale 这类**（`work-vpn`）只告诉用户「它可能和虚拟网卡模式冲突，测的时候先断开」，不要劝他关掉或卸载。
6. **浏览器语言只改用户用来上 AI 的那个浏览器、那个用户资料。** 默认是脚本列出的「最后使用」的那个；用户有多个资料时先问他用哪个。浏览器开着就改不了，让用户自己完全退出，不要替他强行关掉。
7. **网络检测只用 <https://check.xiaoxiaodong.ai/>。** 不要用 ipinfo、browserleaks、ip.net.coffee 或命令行 STUN 去测，也不要把用户的 IP 发给别的网站。
8. **全程不要退出、重启 Clash Verge，也不要改它的设置文件。** 你自己（Codex）就是通过它上网的，退出它你就断线了，任务做不完。它的开关只能在界面上点，点完立刻生效。
9. 定位那一项检测站读不到，要用户自己在页面上点「我已关闭定位」。不要替用户说「已经关了」，要他自己看过系统设置。

## 第一步：看现在的状态

本目录记为 `$SKILL`（本 SKILL.md 所在目录；如果是从下载的项目里读到本文件，就是 `项目目录/skills/xiaoxiaodong-computer`）。用户只给了 GitHub 地址时，先把项目下载到本机：有 git 就 `git clone https://github.com/nevertoday/xiaoxiaodong-vps.git`；Windows 没有 git 就用 PowerShell 下载 <https://github.com/nevertoday/xiaoxiaodong-vps/archive/refs/heads/main.zip> 并解压。不要让用户自己装 git，也不要让他手动敲命令。

- **Mac**：`bash "$SKILL/scripts/mac.sh" status`
- **Windows**：`powershell -NoProfile -ExecutionPolicy Bypass -File "$SKILL\scripts\windows.ps1" status`

（下面写 `run 命令` 时，Mac 就是 `bash "$SKILL/scripts/mac.sh" 命令`，Windows 就是上面那行把 `status` 换成命令。）

每行是 `状态 项目 说明`。`OK` 不用管，`FIX` 要改，`INFO` 只是告诉你，`FAIL`/`SKIP` 是这一步没做成。各项含义：

| 项目 | 是什么 | 怎么改 |
|---|---|---|
| clash-verge / clash-config | 没装、没开、没导入订阅 | 没装：按教程装（Mac <https://vps.xiaoxiaodong.ai/howto/clash-verge-mac/>，Windows <https://vps.xiaoxiaodong.ai/howto/clash-verge-windows/>），订阅在桌面「我的服务器-名称-订阅和账号.md」里，让用户自己复制。没开：`run open-clash` |
| tun / strict-route | 虚拟网卡模式、严格路由（只有 Windows） | 第三步，界面上点 |
| clash-ipv6 / dns-override / clash-mode / clash-dns | Clash 的 IPv6 开关、DNS 覆写、规则模式、订阅的 DNS | 第三步，界面上点 |
| other-proxy / work-vpn | 别的代理软件 / 公司 VPN | 见「必须遵守」第 5 条 |
| system-ipv6 | 电脑正在用的网络开着 IPv6 | 第四步 `fix-system` |
| timezone | 时区不是洛杉矶、自动设置开着、Windows 夏令时关着 | 第四步 `fix-system` |
| location | 定位服务（Mac 读不到，显示 INFO） | 第五步 |
| lang | 浏览器第一语言 | 第六步 |

用户没装 Clash Verge、用的是路由器上的 OpenClash 或别的方式上网时，clash 那几行可以不管，以检测站结果为准。

## 第二步：告诉用户要改什么

用两三句话说清楚：哪几项没过、你打算怎么改、改完会怎样。例如：

```text
检查完了，有 4 项要改：
1. Clash Verge 还没开虚拟网卡模式，我一步步告诉你在哪里点（这是 DNS 和 WebRTC 泄露的原因）；
2. 时区改成洛杉矶、关掉 Wi-Fi 的 IPv6：我来改，电脑会弹一次密码框（Windows 是「是否允许」），需要你输入开机密码或点「是」；
3. 关掉定位：我打开设置页面，你点一下开关；
4. Chrome 的第一语言改成英语（中文排第二，中文网页照常显示）：需要你先完全退出 Chrome。
可以开始吗？
```

## 第三步：Clash Verge（界面上点，一次一步）

按脚本报的 `FIX` 项，只说需要改的那几步，每步等用户回复再说下一步：

1. **更新订阅**：左侧「订阅」，在正在用的订阅上点右键（或「⋯」）>「更新」。
2. **虚拟网卡模式**：先告诉用户「打开后网络会重新接管，我可能断开几秒，断了就在对话里说『继续』」。左侧「设置」>「系统设置」>「虚拟网卡模式」打开。提示要先装服务就点「安装服务」（Windows 点「是」，Mac 输入开机密码）。打开后首页显示「TUN 模式已启用」。
3. **严格路由**（只有 Windows）：「虚拟网卡模式」旁边的齿轮 > 打开「严格路由」> 保存。
4. **IPv6 和 DNS 覆写**：「设置」>「Clash 设置」里，「IPv6」关闭，「DNS 覆写」关闭。
5. **规则模式**：左侧「代理」页面上方选「规则」。

做完 `run status`，这几行都是 `OK` 再往下。卡住时按仓库里的修复手册处理：<https://github.com/nevertoday/xiaoxiaodong-vps/blob/main/docs/Clash-Verge-WebRTC泄露修复手册.md> 第 7 节故障对照表。

## 第四步：时区和 IPv6（脚本改）

先告诉用户会弹出密码框（Mac）或「是否允许此应用对你的设备进行更改」（Windows），再运行 `run fix-system`。Mac 可以加 `--prompt "用户语言写的一句说明"`，显示在密码框上。

它做三件事：关掉「自动设置时区」，时区设成洛杉矶（Windows 同时打开夏令时），把**当前在用的网络**的 IPv6 关掉（Mac 设成「仅本地链接」，Windows 取消勾选「Internet 协议版本 6」）。关 IPv6 时网络可能断开几秒（Windows 更明显），先告诉用户：断了就在对话里说「继续」。

输出最后会复查时区和 IPv6。用户取消了密码框，什么都不会改，问他要不要再来一次。

Windows 上 `fix-system` 之后 system-ipv6 还报 `public IPv6 address on vEthernet ...`：那是 Hyper-V 或 WSL 的虚拟交换机，脚本只改真实网卡，不动它。如实告诉用户这块虚拟网卡还有 IPv6，以检测站 IPv6 那一项为准；检测站也没过，再问用户要不要在这块网卡的属性里取消勾选「Internet 协议版本 6」（可能影响他的虚拟机联网）。

提醒用户：**以后换了网络**（比如 Wi-Fi 换成网线），新的那块网卡要再关一次 IPv6，再说一次「帮我把电脑调到 100 分」就行。

## 第五步：关闭定位（用户点）

`run open-location` 打开设置页面，请用户关掉：

- Mac：「定位服务」总开关（会要开机密码）。
- Windows 11：「定位服务」；Windows 10：点「更改」，把「此设备的位置」关掉。

Windows 上关好后 `run status` 的 location 会变成 `OK`；Mac 读不到，请用户看一眼开关确实关了。

## 第六步：浏览器第一语言（脚本改）

1. `run profiles chrome`（或 edge、brave、firefox）列出用户资料，Mac 上 `last used` 列是 `last`、Windows 上 `Last` 列是 `True` 的，是最后用的那个。用户只有一个资料就不用问；有多个就问他上 AI 用的是哪个。
2. 请用户**完全退出**这个浏览器：Mac 按 Command+Q；Windows 连任务栏右下角托盘里的图标也要右键退出，Edge 可能还在后台（「启动增强」），脚本会提示。
3. `run fix-lang chrome`（指定资料：`run fix-lang chrome "Profile 3"`）。英语放到第一位，原来的语言排在后面，中文网页照常显示。改之前会在同一文件夹留一份 `Preferences.xxd-backup`。
4. 告诉用户：Chrome 开着「同步」的话，这个语言设置可能同步到他别的电脑上。

Safari 跟着系统语言走，改它就得把整个系统界面改成英文。建议用户在 Chrome 里上 AI、做检测，不要为了 Safari 改系统语言；用户坚持要改，告诉他在「系统设置」>「通用」>「语言与地区」里自己把 English 拖到最上面。

## 第七步：复查，然后在检测站确认

1. `run status`：除了 `INFO`，全部是 `OK`。
2. 请用户**完全退出浏览器再打开**（时区和语言是浏览器启动时读的）。
3. 用刚才改了语言的那个浏览器、那个资料打开 <https://check.xiaoxiaodong.ai/>，等它跑完（十几秒）。
4. 定位那一项会显示「等你确认」：请用户点「我已关闭定位」。
5. 请用户告诉你分数；没满分的话，把页面上「没过：」那一行念给你，或者截图。

没满分时按项处理：

| 检测站没过的项 | 处理 |
|---|---|
| DNS 没有泄露、且能查到 IP | 回第三步：更新订阅、虚拟网卡模式、DNS 覆写关闭。还不行看修复手册第 7 节 |
| WebRTC 没有泄露、且能查到 IP | 显示泄露：回第三步。显示「被关掉了」「没读到地址」：以前装过限制 WebRTC 的扩展或改过设置，按修复手册第 9 节撤销 |
| 时区 | 回第四步；显示 Etc/GMT+8 是 Windows 夏令时没开，`fix-system` 会打开。改完要完全退出浏览器 |
| 第一语言 | 用户测的浏览器或资料不是你改的那个，或者浏览器没完全退出 |
| IPv6 | 回第三步（Clash 的 IPv6 开关）和第四步（换过网络就再跑一次） |
| 出口 IP 在洛杉矶 / 线路是 DMIT 或搬瓦工 | 流量没走这台服务器：其他代理没退出、节点选错，或者用户的服务器不在洛杉矶。这不是电脑设置能改的，如实告诉用户 |
| ChatGPT 和 Claude 都能打开 | 代理没开、虚拟网卡模式没开，或者规则把它们分到了不能用的节点。不要改订阅，请用户在「代理」页面换一个美国节点再测 |
| 定位已关闭 | 用户还没点「我已关闭定位」 |

## 第八步：交付

用几句话告诉用户：

- 改了哪些（时区、哪个网络的 IPv6、哪个浏览器资料的语言），Clash Verge 现在的设置；
- 以后要注意：虚拟网卡模式一直开着；Clash 的 IPv6 和 DNS 覆写保持关闭；换了网络（尤其换网卡）、出差每连一个新 Wi-Fi，都先在 <https://check.xiaoxiaodong.ai/> 测一遍；
- 想改回来怎么做（见下一节）。

## 用户要改回来时

- **时区**：Mac「系统设置」>「通用」>「日期与时间」打开「使用你的当前位置自动设定时区」；Windows「设置」>「时间和语言」>「日期和时间」打开「自动设置时区」。
- **IPv6**：Mac「网络」> 那个网络 >「详细信息」>「TCP/IP」>「配置 IPv6」改回「自动」；Windows 在网卡属性里重新勾选「Internet 协议版本 6」。
- **浏览器语言**：在浏览器的语言设置里把原来的语言移回最上面；或者在浏览器完全退出时，用同一文件夹里的 `Preferences.xxd-backup` 覆盖 `Preferences`（Firefox 是 `user.js.xxd-backup`，没有备份就删掉 `user.js` 里 `intl.accept_languages` 那一行）。
- **定位**：在同一个设置页面打开。改回去之后检测站这几项就过不了，先告诉用户这一点。
