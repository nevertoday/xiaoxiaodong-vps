// The interactive SVG and the downloadable GIF share this timeline. Times are in seconds.
// Everything drawn here is illustrative. No file, drive or subscription is read.
export const starts = [0, 3.6, 7.6, 10.8, 13.6, 18.4, 22, 25.2, 28.4, 31.2, 35.2, 40.8, 45.2, 50.8];
export const duration = 56;
export const viewBox = "0 0 840 360";
export const gifViewBox = "0 0 840 456";
const cardName = "SanDisk microSD", cardSize = "32 GB";
const notes = [
  ["选电脑里的固件，点 Flash from file", "Click Flash from file for a local image."],
  ["在下载目录选中 R4S 固件镜像", "Find the R4S image in Downloads."],
  ["核对文件名，点右下角「打开」", "Check the filename, then click Open."],
  ["确认已载入镜像，点 Select target", "Check the image and click Select target."],
  ["核对新增设备和卡上标的容量，只选这张卡", "Check the new drive and its capacity."],
  ["再核对一次，点 Flash! 会清空整张卡", "Check again. Flash! erases the whole card."],
  ["正在写入，保持读卡器连接", "Writing. Keep the reader connected."],
  ["等待校验完成，先别拔卡", "Wait for validation. Leave the card in."],
  ["即使进度到了 100%，仍要等结果", "Even at 100%, wait for the result."],
  ["确认校验通过、一个目标成功、无报错", "Check for one success and no errors."],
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
const button = (x, y, w, label, enabled) =>
  box(x - w / 2, y - 29, w, 58, enabled ? blue : "#354354") +
  text(x, y + 9, label, 27, enabled ? dark : muted);
const check = (x, y) =>
  `<path transform="translate(${x} ${y})" d="M-8 0l5 5L9-7" fill="none" stroke="${dark}" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>`;

function mainScreen(step) {
  const file = step > 0, card = step >= 5;
  const icons = [
    '<path d="M-28-38H9L28-19V38H-28ZM9-38v20h19M-14 2h28M-14 16H6"/>',
    '<path d="M-29-15l23-23h35v76h-58zM-4-27v15M7-27v15M18-27v15M-16 9h32M-16 22H0"/>',
    '<path d="M5-40L-26 5H-3l-5 35L27-7H2Z"/>',
  ];
  const active = !file ? 0 : !card ? 1 : 2;
  return icons.map((shape, i) => {
    const x = 156 + i * 264;
    const color = i < active ? green : i === active ? blue : "#72849a";
    const label = ["Flash from file", "Select target", "Flash!"][i];
    const dots = i < 2 ? `<path d="M${x + 67} 161h130" stroke="${i < active ? green : "#50647b"}" stroke-width="5" stroke-linecap="round" stroke-dasharray="1 14"/>` : "";
    return dots + `<g transform="translate(${x} 161)" fill="none" stroke="${color}" stroke-width="5" stroke-linejoin="round" stroke-linecap="round">${shape}</g>` +
      (i < active ? text(x, 259, i ? cardName : "R4S.img", i ? 26 : 30) + text(x, 298, i ? cardSize : "Change", 24, i ? white : blue, "middle", false)
        : button(x, 264, 238, label, i === active));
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

function targetDialog(selected, en) {
  return box(66, 78, 708, 262, "#273444", 12) +
    text(98, 119, "Select target", 27, white, "start") +
    [[cardName, cardSize], ["USB SSD", "1 TB"]].map(([name, size], i) => {
      const y = 162 + i * 59;
      const on = !i && selected;
      return box(90, y - 26, 660, 53, on ? "#154d6a" : dark, 5) +
        box(108, y - 13, 26, 26, on ? blue : "#627084", 4) +
        (on ? check(121, y) : box(111, y - 10, 20, 20, dark, 2)) +
        text(157, y + 9, name, 27, on ? white : muted, "start", on) +
        text(721, y + 9, size, 27, on ? white : muted, "end", on);
    }).join("") +
    text(103, 301, en ? "May show the reader name" : "这里也可能显示读卡器名称", 24, "#ffcf71", "start", false) +
    button(637, 293, 226, selected ? "Select 1" : "Select", selected);
}

function status(step, en) {
  if (step === 9) return `<circle cx="420" cy="145" r="47" fill="${green}"/>
    <path d="M397 144l15 16 32-34" fill="none" stroke="${dark}" stroke-width="9" stroke-linecap="round" stroke-linejoin="round"/>` +
    text(420, 247, "Flash Completed!", 43, green) +
    text(420, 302, (en ? "1 Successful target" : "1 个目标成功") + "   ·   " + cardName, 30);
  if (step === 8) return text(420, 168, "Finishing…", 44) +
    text(420, 252, en ? "Leave the reader connected" : "正在收尾，请勿拔卡", 33, "#ffcf71");
  return text(112, 165, step === 6 ? "Flashing…" : "Validating…", 40, white, "start") +
    box(112, 203, 616, 22, "#39495b", 11) +
    text(420, 287, `R4S.img   →   ${cardName}   ·   ${cardSize}`, 27, muted, "middle", false);
}

// Mouse paths are [local time, x, y, click]. The chooser stays open until confirmation.
const paths = [
  [[0, 374, 307], [2.6, 230, 279, true]],
  [[0, 230, 279], [0.8, 336, 118], [1.6, 273, 179, true]],
  [[0, 273, 179], [0.9, 385, 306], [1.25, 385, 306], [2.4, 747, 311, true]],
  [[0, 747, 311], [1.7, 479, 277, true]],
  [[0, 479, 277], [1.6, 121, 162, true], [2.4, 121, 162], [4.1, 706, 301, true]],
  [[0, 490, 321], [1, 476, 290], [1.6, 476, 290], [2.9, 738, 277, true]],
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
  if (step === 0) drawing = mainScreen(step) + outline(30, 228, 252, 72) +
    text(156, 336, en ? "Local file" : "从文件烧录", 25, "#ffcf71");
  else if (step === 1 || step === 2) drawing = fileDialog(en, step === 2 || t >= path[2][0], step === 2);
  else if (step === 3 || step === 5) drawing = mainScreen(step);
  else if (step === 4) drawing = targetDialog(t >= path[1][0], en);
  else if (step <= 9) drawing = status(step, en);
  else if (step <= 11) drawing = ejectScreen(en, step === 11);
  const title = step >= 12 ? (en ? "Card transfer" : "取卡与插卡") :
    step >= 10 ? (en ? "Safe removal" : "安全弹出") :
    step === 1 || step === 2 ? (en ? "Open local firmware" : "选择电脑里的固件") : "balenaEtcher";
  const base = box(0, 0, 840, 360, dark, 0) + box(0, 0, 840, 62, "#253140", 0) +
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
    const color = step === 6 ? blue : green;
    overlay = box(112, 203, 616 * fraction, 22, color, 11) +
      text(728, 165, Math.floor(100 * fraction) + "%", 38, color, "end");
  }
  if (step === 12) overlay = removeReader(t, en);
  if (step === 13) overlay = insertCard(t, en);
  return { step, note, base, footer, overlay };
}
