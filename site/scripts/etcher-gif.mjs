// Run from site/ with "node scripts/etcher-gif.mjs". Requires FFmpeg and a Chinese font.
// GIFs are checked in so ordinary builds need neither a video encoder nor local fonts.
import { execFileSync } from "node:child_process";
import { mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import sharp from "sharp";
import { duration, frame, gifViewBox } from "../src/components/etcher.mjs";

const dir = mkdtempSync(join(tmpdir(), "r4s-etcher-"));
const fps = 12;
try {
  for (const lang of ["zh", "en"]) {
    for (let n = 0; n < fps * duration; n++) {
      const { base, footer, overlay } = frame(n / fps, lang === "en");
      const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="${gifViewBox}" font-family="Helvetica Neue,PingFang SC,sans-serif">${base}${footer}${overlay}</svg>`;
      await sharp(Buffer.from(svg)).png().toFile(join(dir, n + ".png"));
    }
    const out = `public/img/etcher-r4s-${lang}.gif`;
    execFileSync("ffmpeg", [
      "-hide_banner", "-loglevel", "error", "-y", "-framerate", String(fps), "-i", join(dir, "%d.png"),
      "-filter_complex", "split[a][b];[a]palettegen[p];[b][p]paletteuse=dither=none:diff_mode=rectangle",
      "-loop", "0", out,
    ], { stdio: "inherit" });
    console.log(out);
  }
} finally {
  rmSync(dir, { recursive: true, force: true });
}
