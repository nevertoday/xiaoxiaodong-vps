# XXD VPS

[中文](./README.md) · **English** · [한국어](./README.ko.md) · [日本語](./README.ja.md) · [العربية](./README.ar.md) · [Español](./README.es.md) · [Français](./README.fr.md) · [Русский](./README.ru.md) · [Deutsch](./README.de.md) · [Português](./README.pt.md)

Travelling to a country where the internet is hard to use? Keep using the websites and AI tools you rely on.

<a href="https://vps.xiaoxiaodong.ai/en/"><picture><source media="(prefers-color-scheme: dark) and (max-width: 600px)" srcset="docs/readme/button-en-narrow-dark.svg"><source media="(max-width: 600px)" srcset="docs/readme/button-en-narrow-light.svg"><source media="(prefers-color-scheme: dark)" srcset="docs/readme/button-en-dark.svg"><img src="docs/readme/button-en-light.svg" width="100%" alt="Learn step by step: set up, then verify · Start learning · vps.xiaoxiaodong.ai/en"></picture></a>

Step-by-step tutorial website: <https://vps.xiaoxiaodong.ai/en/> (Chinese version: <https://vps.xiaoxiaodong.ai>; mirror: <https://nevertoday.github.io/xiaoxiaodong-vps/en/>)

**Set up and test your work connection before traveling abroad.** Rent a server (VPS) and let Codex configure it. Where Ethernet is available and personal routers are allowed, take an R4S and a Wi-Fi router. Connect your computer and phone to your own Wi-Fi. Prepare a backup on each device for Wi-Fi-only stays and cellular data.

## What you get

- **Your own connection** for your computer, phone and router. A main node and a backup node: if one fails, it switches to the other automatically.
- **Built-in routing rules.** The R4S uses your subscription to decide which sites to reach directly over the local connection and which to reach through your server.
- **CLIProxyAPI**: your own API endpoint and admin panel, updated to the latest version automatically.
  - ⚠️ **Don't connect a Claude account to CLIProxyAPI**: Anthropic's policy doesn't allow it. OpenAI has said ChatGPT accounts can be used this way — I personally love using it to make images.
- **Secure**: the server only accepts the key on your computer, and uses a proper HTTPS certificate, so browsers never warn "not secure".
- **Almost no upkeep**: certificates, rules and CLIProxyAPI update themselves, and the configuration is backed up every day.

## Four steps

### 1. Install Codex on your computer

Codex is OpenAI's AI app; you sign in with a paid ChatGPT plan. It goes on **your own computer**, not on the server.

- **Beginners**: install the desktop app. On Windows, search for **Codex** in the Microsoft Store and install it; on a Mac, download it from the [Codex website](https://openai.com/codex/). Open it and sign in with your ChatGPT account.
- **Experienced users**: use the [Codex](https://github.com/openai/codex) command line. Already installed? Run `codex` in your terminal and just talk to it.

No ChatGPT plan? Step 3 on the [tutorial website](https://vps.xiaoxiaodong.ai/en/guide/3-deploy/) has a "Type it yourself" route.

### 2. Buy a server

Right now, go with **BandwagonHost** — it's what I use myself.

I recommend this kind of server because of **lessons I paid for with real money and learned the hard way**: its routes are optimized for connections from mainland China, and it's so stable it turned me into a die-hard fan.

**[Buy BandwagonHost](https://bandwagonhost.com/aff.php?aff=83651&a=add&pid=88&billingcycle=quarterly&configoption%5B17%5D=55)**

The plan in this link includes **2 TB of traffic per month** and 2 GB of RAM, in a Los Angeles CN2 GIA data center — more than enough for you and your family.

The ~~[1 TB plan](https://bandwagonhost.com/aff.php?aff=83651&a=add&pid=87&billingcycle=quarterly&configoption%5B17%5D=55)~~ I recommended before is out of stock and can't be ordered right now.

[DMIT](https://www.dmit.io/aff.php?aff=23544) is another one I really like using, but it's out of stock at the moment. No need to wait for it.

**Why only these two?** BandwagonHost and DMIT are the two I kept after a lot of testing, and the only ones I can recommend with confidence right now. The plan in the link above is also the only entry-level plan either of them has in stock at the moment. Many other providers look fine at first but are full of pitfalls: they work on ordinary days, then can't hold up when things get tense — connections drop or won't connect at all, and with AI services that can even put your account at risk. I've been burned by this so many times that I'm honestly worn out by it, so my advice is to buy here and skip the detours I went through.

> These are all my referral links. I may earn a commission if you buy through them, and I will use that income for charitable work. Prices and stock are as shown on the official sites.

The system must be **Ubuntu 24.04**: BandwagonHost doesn't let you pick it when ordering, so reinstall it once in KiwiVM after the server is ready ([how](https://vps.xiaoxiaodong.ai/en/guide/2-buy-server/#switch-the-os-to-ubuntu)), then use the new root password. Once the server is ready, write down three things from the control panel: **server IP, root password (or key file) and SSH port**. On BandwagonHost, also note the **VEID and API key** (on the API page in KiwiVM's left menu — [how to find them](https://vps.xiaoxiaodong.ai/en/howto/traffic-and-ip/)) so the traffic your apps show matches the dashboard.

After buying, you don't log in to the server or install anything on it — the next step is Codex's job.

### 3. Let Codex set it up

Open Codex from step 1 (any other AI tool that can run commands on your computer works too). Copy the text below, fill it in and send it:

```text
Please set up my new server using the "XXD VPS" plan.
Only manage the specified VPS. Do not access my router or ask for its password or backups.

Plan: https://github.com/nevertoday/xiaoxiaodong-vps
First download this project to my computer and read
skills/xiaoxiaodong-vps/SKILL.md in full. Follow its steps and rules
exactly, and use the project's scripts for setup and verification.
Please talk to me in English.

My server:
- IP:
- Login: initial password (let me type it myself; don't ask me to send it in the chat)
- SSH user and port: default
- Name I want to log in with: bwg
- BandwagonHost VEID and API Key (for official traffic usage; delete this line if it isn't BandwagonHost):
```

What to fill in:

- **IP**: the server IP from the control panel.
- **Login**: if your provider gave you a key file, change it to `key file: path to the file` (a zip is fine).
- **Name**: replace `bwg` with any name you like. Afterwards, typing `ssh that-name` logs you into the server.
- **BandwagonHost**: fill in the VEID and API key on the last line. Your apps then read the traffic quota, usage and reset day straight from BandwagonHost, so 1 TB and 2 TB plans both show correctly. **Not on BandwagonHost? Delete that line**; usage is then shown against 1000 GB a month.

If the user and port are not root / 22, replace "default" with the real values.

Then wait for the AI to finish, usually 10–20 minutes. At one point a password box pops up on your computer; type the server password into it once. **Never paste the password into the chat.** When setup is done, password login is turned off and only this computer can log in.

If the AI can't download the project, [download the ZIP](https://github.com/nevertoday/xiaoxiaodong-vps/archive/refs/heads/main.zip) yourself, unzip it, and add a line to the text above: "The project is already at: folder path".

When it's done, a new file `my-server-your-name-subscriptions-and-accounts-en.md` appears on your desktop with:

- the **OpenClash / Mihomo (Clash YAML)** URL for routers and the **Shadowrocket** URL for iPhone and v2rayN.
- the 3x-ui panel address, username and password;
- the CLIProxyAPI admin address, admin login key, API address and API key.

<details>
<summary>Set up servers often? Install it as a skill and call it in one sentence</summary>

Run once in a terminal:

```bash
git clone https://github.com/nevertoday/xiaoxiaodong-vps.git
mkdir -p ~/.claude/skills ~/.codex/skills
cp -R xiaoxiaodong-vps/skills/xiaoxiaodong-vps ~/.claude/skills/
cp -R xiaoxiaodong-vps/skills/xiaoxiaodong-vps ~/.codex/skills/
cp -R xiaoxiaodong-vps/skills/xiaoxiaodong-computer ~/.claude/skills/
cp -R xiaoxiaodong-vps/skills/xiaoxiaodong-computer ~/.codex/skills/
```

After that, just tell the AI "use xiaoxiaodong-vps to set up my new server" and it will ask you for the server details. To get your computer to 100 on XXD Network Check, say "use xiaoxiaodong-computer to get my computer to 100" (in testing).

</details>

### 4. Connect through the R4S

**Download your YAML file first.** Open the OpenClash URL from the subscriptions and accounts file on your desktop in your browser. [See the download guide or recover the file](https://vps.xiaoxiaodong.ai/en/guide/3-deploy/#how-do-i-get-the-yaml-file).

- **[NanoPi R4S](https://vps.xiaoxiaodong.ai/en/howto/r4s/)** Download [both files](https://vps.xiaoxiaodong.ai/en/howto/r4s/#r4s-downloads). Extract `R4S.zip` and use Etcher to write `R4S.img` to a microSD card you can erase.
- Stop any AI tasks that control your browser or computer. Decline AI requests to sign in to your router or take over a session. Leave WAN unplugged, temporarily connect your computer to LAN and sign in yourself. Upload `R4S-setup.tar.gz` in Restore backup without extracting it. Use only on a fresh matching R4S installation. Sign out after checking the restart.
- Move the computer end of the cable to the WAN port of your Wi-Fi router. Test at home first. Connect R4S WAN to a LAN port on your main router. Connect only your computer to the travel router for now. [Choose a diagram](https://vps.xiaoxiaodong.ai/en/howto/r4s/#5-connect-at-your-destination).
- In [OpenClash](https://vps.xiaoxiaodong.ai/en/howto/openclash/), click Add Config → Upload File. Select your `.yaml` file, click Add Config, then Switch and enable. Once OpenClash shows Running, change the R4S login password under System → Administration → Router Password. Sign out, verify the new password and sign out again. Check your exit IP with other proxies off.
- **[Test ChatGPT on your computer](https://vps.xiaoxiaodong.ai/en/howto/r4s/#r4s-chatgpt)**. Quit local proxy apps, disable browser proxy extensions and disconnect your personal VPN. Send “Hello.” If ChatGPT won’t load or reply, restart the R4S once under System → Reboot → Perform reboot. Wait for OpenClash to show Running, then try again. Once ChatGPT replies, we recommend uninstalling all personal proxy apps on this computer, including Clash Verge Rev, and removing browser proxy extensions. Keep OpenClash running on the R4S.

**Switching from the old guide?** We no longer recommend Clash Verge Rev. Reuse the URL from the OpenClash row in your old login file. Your VPS can stay as it is. Once connected to the R4S, turn off the old system proxy and TUN before checking your exit IP.

For Wi-Fi-only stays or travel without the R4S, see [standalone connections](https://vps.xiaoxiaodong.ai/en/guide/4-clients/#what-if-i-have-no-ethernet-port).

Then open XXD Network Check at <https://check.xiaoxiaodong.ai/?lang=en>. In about fifteen seconds it checks how closely your network looks like a local user in Los Angeles, scored out of 100. What matters most is having no leaks: both "DNS doesn't leak, and its IP is found" and "WebRTC doesn't leak, and its IP is found" should pass (check WebRTC on a computer).

<p align="center"><a href="https://check.xiaoxiaodong.ai/?lang=en"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/check-en-dark.svg"><img src="docs/readme/check-en-light.svg" width="480" alt="Score 100 before you use it · check.xiaoxiaodong.ai"></picture></a></p>

**Didn't score 100 and don't want to fix it yourself? (In testing)** Connect through your router or app first. Send the text below to Codex on your computer. It will check your settings and ask before changing the time zone, browser language or IPv6.

```text
Please adjust this computer to score 100 on XXD Network Check using the "XXD VPS" plan.

Plan: https://github.com/nevertoday/xiaoxiaodong-vps
First download this project to my computer and read skills/xiaoxiaodong-computer/SKILL.md in full.
Follow its steps and rules exactly, and use the project's scripts to check and make changes.
Before changing any setting, show me the list of changes first and wait for me to agree.
If you can't run commands on my computer, tell me right away instead of making me type commands one by one.
Please talk to me in English.
```

## Before you travel

- **Set everything up and test it before you leave.** Once you're on a restricted network, downloading the project or even opening AI tools may get much harder.
- Set up a separate connection on each device you plan to take. Disconnect from your home Wi-Fi and test both nodes using mobile data or a phone hotspot.
- The same server can feel faster or slower depending on where you are and which carrier you use. That's normal. If it won't connect somewhere, try another network first (hotel Wi-Fi, mobile data, another carrier). If none work, the IP is probably blocked there; your provider can give you a new one.
- Keep the connection to yourself and your family. Don't share it.

## Checking your server later

Send this to the AI (replace `bwg` with your name):

```text
Please check my server using the "XXD VPS" plan: ssh bwg

Plan: https://github.com/nevertoday/xiaoxiaodong-vps
Download the project and read the "以后的复核和维护" (later checks and
maintenance) part of skills/xiaoxiaodong-vps/SKILL.md.
Only check first, tell me what failed and why, and fix things only after I agree.
Don't show passwords, subscription URLs or keys in the chat.
Please talk to me in English.
```

Detailed docs ([troubleshooting](./skills/xiaoxiaodong-vps/references/troubleshooting.md), [design notes](./skills/xiaoxiaodong-vps/references/design.md)) are currently in Chinese; your AI can read them for you.

## Feedback and suggestions

Have a suggestion, or found something unclear or not working as written? [Open an issue on GitHub](https://github.com/nevertoday/xiaoxiaodong-vps/issues), [message me on X](https://x.com/xiaoxiaodong) (@xiaoxiaodong), or add me (Xiaoxiaodong, 小小东) on WeChat. I'll add it to the guide.

<img src="https://vip.xiaoxiaodong.ai/site-assets/wechat-qr.png" width="160" alt="Xiaoxiaodong's WeChat QR code">

## Privacy

- This project contains no information about any real server.
- Every server's passwords, keys, subscription URLs and API keys are freshly generated during setup and stored only on the server and your own computer. The AI doesn't show them in the chat.
- Don't post your login file, subscription URLs or keys anywhere, and don't screenshot them.
- To report a security issue, see [SECURITY.md](./SECURITY.md).

## License

[MIT](./LICENSE)
