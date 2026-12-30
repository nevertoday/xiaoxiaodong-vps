// The interactive SVG and the downloadable GIF share this timeline. Times are in seconds.
// Everything drawn here is illustrative. No file, drive or subscription is read.
export const starts = [0, 3.6, 7.6, 10.8, 13.6, 18.4, 22, 25.2, 28.4, 31.2, 37.2, 42.8, 47.2, 52.8];
export const duration = 58;
export const viewBox = "0 0 840 360";
export const gifViewBox = "0 0 840 456";
const cardName = "SanDisk microSD", cardSize = "32 GB";
const notes = [
  ["选电脑里的固件，点 Flash from file", "Click Flash from file for a local image."],
  ["在下载目录选中 R4S 固件镜像", "Find the R4S image in Downloads."],
  ["核对文件名，点右下角「打开」", "Check the filename, then click Open."],
  ["确认已载入镜像，点 Select target", "Check the image and click Select target."],
  ["核对卡的容量，只选这张卡，点 Select 1", "Check the card size, then click Select 1."],
  ["再核对一次，点 Flash! 会清空整张卡", "Check again. Flash! erases the whole card."],
  ["正在写入，保持读卡器连接", "Writing. Keep the reader connected."],
  ["等待校验完成，不要点 Skip", "Wait for validation. Do not click Skip."],
  ["即使进度到了 100%，仍要等结果", "Even at 100%, wait for the result."],
  ["写好了，不用点 Flash another", "Done. No need to click Flash another."],
  ["已自动弹出可跳过，否则按系统弹出", "Eject if still listed. Skip if already ejected."],
  ["确认已安全弹出，再拔读卡器", "Wait until removal is safe."],
  ["先拔 USB 读卡器，再从中取出 TF 卡", "Unplug the reader, then take out the card."],
  ["R4S 断电插卡，接好网线再通电", "Power off. Insert card, wire LAN, power on."],
];
const blue = "#64caff", green = "#70e6bc", white = "#f6f8fc", muted = "#abb8c9", dark = "#192330";
const text = (x, y, s, size = 27, color = white, anchor = "middle", bold = true) =>
  `<text x="${x}" y="${y}" font-size="${size}" text-anchor="${anchor}" font-weight="${bold ? 600 : 400}" fill="${color}">${s}</text>`;
const box = (x, y, w, h, color, radius = 8) =>
  `<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${radius}" fill="${color}"/>`;
const ink = "#27212a", cream = "#fbf4ee", lemon = "#ffffbc", pink = "#ffcbe3", link = "#57c6ff";
const action = (x, y, w, label, size = 24) =>
  box(x - w / 2, y - 25, w, 50, lemon, 0) + text(x, y + 8, label, size, ink);
const check = (x, y) =>
  `<path transform="translate(${x} ${y})" d="M-8 0l5 5L9-7" fill="none" stroke="${dark}" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>`;

// The 2.1.12 app has a centered title and warm yellow actions. Outlines are tutorial cues.
function appHeader() {
  return `<circle cx="20" cy="23" r="7" fill="#ff6057"/><circle cx="42" cy="23" r="7" fill="#ffbd44"/>
    <circle cx="64" cy="23" r="7" fill="#6b646c"/>` +
    text(420, 39, "Etcher", 28, cream) + text(765, 36, "⚙", 28, cream) +
    `<circle cx="809" cy="26" r="13" fill="${cream}"/>` + text(809, 34, "?", 21, ink);
}

function mainScreen(step) {
  const active = step === 0 ? 0 : step === 3 ? 1 : 2;
  const icons = [
    '<path d="M-24-30H8L24-14V30H-24ZM8-30v16h16M-12-1h24M-12 11H6"/>',
    '<path d="M-26-10l9-18h34l9 18v34h-52zM-26-10h52M-12 8h13M13 8h1"/>',
    '<path d="M5-32L-22 4H-2l-6 28L22-5H2Z"/>',
  ];
  return icons.map((shape, i) => {
    const x = 156 + i * 264;
    const color = i > active ? "#8a828b" : cream;
    const label = ["Flash from file", "Select target", "Flash!"][i];
    const arrow = i < 2 ? `<path transform="translate(${x + 112} 107)" d="M0 0H40m-8-8 8 8-8 8" stroke="#847b86" stroke-width="3" fill="none"/>` : "";
    const icon = `<g transform="translate(${x} 107)" fill="none" stroke="${color}" stroke-width="4" stroke-linejoin="round" stroke-linecap="round">${shape}</g>`;
    if (i < active) {
      return arrow + icon + text(x, 191, i ? cardName : "R4S.img", i ? 25 : 28, cream) +
        text(x, 229, i ? "Change" : "Cancel", 22, link) +
        text(x, 272, i ? cardSize : "269 MB", 23, "#cec6d1", "middle", false);
    }
    if (i > active) return arrow + icon + text(x, 193, label, 25, color);
    const options = i === 0 ? text(x, 257, "Flash from URL", 22, "#cec6d1", "middle", false) +
      text(x, 308, "Clone drive", 22, "#cec6d1", "middle", false) : "";
    return arrow + icon + action(x, 185, 228, label) + outline(x - 121, 153, 242, 64) + options;
  }).join("");
}

const outline = (x,y,w,h) => `<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="12" stroke="#ffbf44" stroke-width="5" fill="none"/>`;

// A light system file dialog separates choosing the local source from picking a target drive.
function fileDialog(en, selected, confirm) {
  const ink = "#1e3045", accent = "#115fba";
  return box(24, 72, 792, 276, "#fff", 12) +
    box(40, 87, 760, 50, "#e9eff6", 7) +
    '<path d="M62 97h16l6 6h19v23H62z" fill="#dc900c"/><path d="M62 106h41v20H62z" fill="#fac453"/>' +
    text(122, 121, en ? "This PC   /   Downloads" : "本机   /   下载", 29, ink, "start") +
    box(40, 145, 760, 65, selected ? accent : "#e0f0ff", 6) +
    text(62, 189, "R4S.img", 37, selected ? white : ink, "start") +
    text(748, 186, en ? "System image" : "系统镜像", 26, selected ? white : accent, "end") +
    (selected ? `<circle cx="775" cy="177" r="15" fill="${green}"/>` + check(775,177) : "") +
    text(62, 250, "R4S-setup.tar.gz", 28, "#65758b", "start", false) +
    text(748, 250, en ? "Settings preset" : "教学设置包", 24, "#65758b", "end", false) +
    box(40, 278, 496, 56, "#eef2f6", 5) +
    text(60, 315, en ? "File name" : "文件名", 24, "#516074", "start", false) +
    text(229, 316, selected ? "R4S.img" : "", 30, ink, "start") +
    box(565, 278, 226, 56, selected ? accent : "#d5dce5") +
    text(678, 316, en ? "Open" : "打开", 31, selected ? white : "#53657b") +
    (confirm ? outline(558,271,240,70) : outline(36,141,768,73));
}

function targetDialog(selected) {
  return box(53, 63, 734, 280, cream, 6) +
    text(85, 104, "Select target", 29, ink, "start") +
    text(152, 142, "Name", 20, "#655f6b", "start") +
    text(563, 142, "Size", 20, "#655f6b", "start") +
    [[cardName, cardSize], ["USB SSD", "1 TB"]].map(([name, size], i) => {
      const y = 176 + i * 54;
      const on = !i && selected;
      return box(77, y - 24, 684, 48, on ? "#e0f2fc" : "#f2ece7", 1) +
        box(108, y - 13, 26, 26, on ? link : "#8b8991", 3) +
        (on ? check(121, y) : box(111, y - 10, 20, 20, cream, 1)) +
        text(152, y + 9, name, 26, ink, "start", on) +
        text(563, y + 9, size, 26, ink, "start", on);
    }).join("") +
    text(494, 308, "Cancel", 23, ink) +
    box(573, 275, 185, 50, ink, 1) +
    text(665, 309, selected ? "Select 1" : "Select 0", 25, cream) +
    (selected ? outline(567, 269, 197, 62) : outline(72, 149, 694, 54));
}

// Etcher loads this optional panel from the web. Keep it subdued and leave the focus on the result.
function infoPanel() {
  return box(311, 0, 529, 360, "#312834", 0) + `<g opacity=".76">` +
    text(384, 97, "Task", 17, cream, "start") + text(650, 97, "Solution", 17, cream, "start") +
    '<path d="M384 106h235m31 0h113" stroke="#b7aab7"/>' +
    `<circle cx="393" cy="132" r="8" fill="${lemon}"/><path d="M389 132l3 3 5-6" fill="none" stroke="${ink}" stroke-width="2"/>
      <rect x="387" y="163" width="12" height="12" fill="none" stroke="${cream}" stroke-width="2"/>` +
    text(411, 138, "Flash device", 17, cream, "start", false) + text(650, 138, "Etcher", 21, cream, "start") +
    text(411, 175, "Update and manage devices", 16, cream, "start", false) + text(650, 175, "balena", 21, cream, "start") +
    text(575, 227, "Etcher is just one tool in your kit", 21, cream) +
    box(384, 245, 382, 4, "#837787", 2) + box(435, 258, 280, 4, "#837787", 2) +
    `<rect x="472" y="285" width="206" height="43" stroke="#b7aab7" fill="none"/>` +
    text(575, 313, "Find out more", 18, cream) + "</g>";
}

function status(step) {
  if (step === 9) return infoPanel() +
    '<path d="M131 89l9-19h33l-9 19zM131 91h33" fill="#c9bec9" stroke="#c9bec9" stroke-width="2"/>' +
    '<circle cx="161" cy="99" r="16" fill="#45e634"/>' + check(161, 99) +
    text(155, 138, "R4S.img", 19, cream) +
    text(155, 196, "Flash Completed!", 27, cream) +
    '<circle cx="40" cy="229" r="8" fill="#45e634"/>' +
    text(57, 236, "1 Successful target", 22, cream, "start") +
    text(155, 262, "Effective speed: 13.3 MB/s", 15, "#d7ced8", "middle", false) +
    action(155, 309, 224, "Flash another", 21);
  const finishing = step === 8;
  return infoPanel() +
    '<path d="M30 83h15l7 7v18H30zM45 83v8h7M28 134h25v18H28zM33 143h6" fill="none" stroke="#cec6d1" stroke-width="2"/>' +
    text(68, 104, "R4S.img", 23, cream, "start") +
    text(68, 151, cardName, 23, cream, "start") +
    text(25, 222, ["Flashing...", "Validating...", "Finishing..."][step - 6], 21, cream, "start") +
    (finishing ? "" : text(286, 222, step === 6 ? "Cancel" : "Skip", 18, "#cdc1ce", "end", false)) +
    box(25, 240, 261, 17, finishing ? pink : "#100f13", 9);
}

// Mouse paths are [local time, x, y, click]. The chooser stays open until confirmation.
const paths = [
  [[0, 374, 307], [2.6, 230, 193, true]],
  [[0, 230, 193], [0.8, 336, 118], [1.6, 273, 179, true]],
  [[0, 273, 179], [0.9, 385, 306], [1.25, 385, 306], [2.4, 747, 311, true]],
  [[0, 747, 311], [1.7, 479, 192, true]],
  [[0, 479, 192], [1.6, 121, 176, true], [2.4, 121, 176], [4.1, 706, 301, true]],
  [[0, 490, 321], [1, 476, 274], [1.6, 476, 274], [2.9, 738, 195, true]],
];
function cursor(path, t) {
  const end = path.findIndex(([time]) => time > t);
  const [at, x, y, clicked] = path[end < 0 ? path.length - 1 : end - 1];
  const [bt, bx, by] = path[end] ?? [at + 1, x, y];
  const p = slide((t - at) / (bt - at));
  const u = (t - at) / 0.45;
  const pulse = clicked && u < 1 ? `<circle r="${12 + u * 37}" fill="none" stroke="#ffcb61" stroke-width="6" opacity="${1 - u}"/>` : "";
  return `<g transform="translate(${x + (bx - x) * p} ${y + (by - y) * p})">${pulse}
    <path d="M0 0L5 36l8-9 8 15 8-5-8-14 12-1Z" fill="#fff" stroke="#0b121a" stroke-linejoin="round" stroke-width="3"/></g>`;
}

function ejectScreen(en, done) {
  const windows = done ? (en ? "Safe to remove hardware" : "提示可以安全移除硬件") : (en ? "Eject USB reader" : "弹出 USB 读卡器");
  const mac = done ? (en ? "Card icon disappears" : "卡的图标已消失") : (en ? "Eject the card" : "推出存储卡");
  return text(420, 118, done ? (en ? "Check your system" : "按你的系统确认") :
    (en ? "If the device is still listed" : "电脑上还有弹出选项时"), 30, done ? green : white) +
    [windows, mac].map((label, i) => {
      const y = 185 + 96 * i;
      return box(44, y - 37, 752, 74, "#29384b") +
        text(70, y + 10, i ? "macOS" : "Windows", 31, white, "start") +
        text(272, y + 9, label, en ? 27 : 30, done ? green : blue, "start") +
        (done ? `<circle cx="746" cy="${y}" r="20" fill="${green}"/>` + check(746, y) :
          `<path transform="translate(746 ${y})" d="M-21 7l21-25L21 7zM-21 13h42v7h-42z" fill="${blue}"/>`);
    }).join("");
}

const slide = t => (1 - Math.cos(Math.PI * Math.min(1, Math.max(0, t)))) / 2;
const tfCard = (x, y, flip = false) => `<g transform="translate(${x} ${y})">
  <g transform="${flip ? "translate(108 0) scale(-1 1)" : "translate(0 0)"}">
    <path d="M0-33h108v66H21L0 13Z" fill="#263647" stroke="#edf4ff" stroke-width="3"/>
    <path d="M8-23h22M8-12h22M8-1h22M8 10h22" stroke="#ffd383" stroke-width="6"/>
  </g>${box(flip ? 4 : 36, -29, 68, 28, "#c62936", 3)}
  ${text(flip ? 38 : 70, -9, "SanDisk", 16)}
  ${text(flip ? 38 : 70, 23, "TF", 22)}
</g>`;
const arrow = (x, y) => `<path transform="translate(${x} ${y})" d="M0 0h56m-16-16L56 0 40 16" stroke="${green}" stroke-width="7" stroke-linecap="round" stroke-linejoin="round" fill="none"/>`;

function removeReader(t, en) {
  const unplug = slide((t - 0.6) / 1.4), take = slide((t - 3) / 1.4);
  const x = 198 + 135 * unplug;
  const part = t < 2.6 ? (en ? "1   Unplug the USB reader" : "①   拔出 USB 读卡器") :
    (en ? "2   Remove the microSD card" : "②   从读卡器取出 TF 卡");
  return text(420, 119, part, 32, green) +
    tfCard(x + 194 + 137 * take, 215) +
    box(x - 53, 194, 56, 42, "#c1cdda", 2) + box(x - 40, 201, 11, 10, dark, 1) + box(x - 40, 219, 11, 10, dark, 1) +
    box(x, 165, 246, 100, "#465c73", 10) + box(x + 223, 176, 17, 78, dark, 4) +
    text(x + 110, 225, en ? "Card reader" : "读卡器", 30) +
    box(29, 143, 169, 138, "#e0e9f5", 9) + box(41, 155, 145, 109, "#34485d", 3) +
    text(113, 223, en ? "PC" : "电脑", 31) + box(17, 281, 193, 13, "#a9bdd3", 5) +
    (t < 2.6 ? arrow(207, 314) : arrow(599, 303));
}

function insertCard(t, en) {
  const inserted = slide((t - 0.8) / 1.8);
  return text(420, 117, en ? "R4S  ·  Power disconnected" : "R4S 保持断电", 35, "#ffcf71") +
    tfCard(116 + inserted * 358, 214, true) +
    (inserted < 0.21 ? arrow(312, 214) : "") +
    box(434, 157, 292, 118, "#465c73", 12) +
    box(442, 174, 12, 80, dark, 4) + text(589, 226, "NanoPi R4S", 35) +
    (inserted === 1 ? text(420, 330, en ? "Card in place. Connect LAN, then power." : "卡已插好，接 LAN 网线后再通电", 28, green)
      : text(420, 330, en ? "Insert the card into the microSD slot" : "找到 microSD 卡槽，按机身标识插入", 28));
}

export function frame(seconds, en) {
  const step = starts.findLastIndex(s => seconds >= s);
  const t = seconds - starts[step];
  const path = paths[step];
  const note = notes[step][en ? 1 : 0];
  let drawing = "";
  if (step === 0) drawing = mainScreen(step);
  else if (step === 1 || step === 2) drawing = fileDialog(en, step === 2 || t >= path[2][0], step === 2);
  else if (step === 3 || step === 5) drawing = mainScreen(step);
  else if (step === 4) drawing = targetDialog(t >= path[1][0]);
  else if (step <= 9) drawing = status(step);
  else if (step <= 11) drawing = ejectScreen(en, step === 11);
  const app = step <= 9 && step !== 1 && step !== 2;
  const title = step >= 12 ? (en ? "Card transfer" : "取卡与插卡") :
    step >= 10 ? (en ? "Safe removal" : "安全弹出") :
    (en ? "Open local firmware" : "选择电脑里的固件");
  const base = app ? box(0, 0, 840, 360, ink, 0) + drawing + appHeader() :
    box(0, 0, 840, 360, dark, 0) + box(0, 0, 840, 62, "#253140", 0) +
    text(30, 41, title, 29, white, "start") +
    text(810, 40, en ? "R4S   /   Demo" : "R4S   /   操作示意", 23, muted, "end", false) +
    drawing;
  // The website typesets the note as reflowable HTML. The GIF needs it in the picture.
  const footer = box(0, 360, 840, 96, "#eff5fb", 0) +
    text(22, 418, `${step + 1} / ${starts.length}`, 23, "#46607c", "start") +
    text(131, 419, note, en ? 28 : 32, dark, "start");
  let overlay = path ? cursor(path, t) : "";
  if (step === 6 || step === 7) {
    const fraction = Math.min(1, t / 2.9);
    overlay = box(25, 240, 261 * fraction, 17, pink, 9) +
      text(211, 222, Math.floor(100 * fraction) + "%", 21, pink, "end");
  }
  if (step === 9) {
    const opacity = slide(t / 0.8);
    overlay = `<rect x="17" y="160" width="276" height="86" rx="12" fill="none" stroke="#82ed9c" stroke-width="4" opacity="${opacity}"/>`;
  }
  if (step === 12) overlay = removeReader(t, en);
  if (step === 13) overlay = insertCard(t, en);
  return { step, note, base, footer, overlay };
}
