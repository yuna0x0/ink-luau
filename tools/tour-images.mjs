// node tools/tour-images.mjs FOLDER
// Studio window captures at 2x. Only the square crops belong in the plugin.
// Rojo imports the compressed RGBA pixels as StringValues, separate from scripts.
import { execFileSync } from "node:child_process";
import { mkdirSync, readdirSync, writeFileSync } from "node:fs";
import { join } from "node:path";

const folder = process.argv[2];
const output = new URL("../plugin/TourImages/", import.meta.url);
mkdirSync(output, { recursive: true });

function image(name, crop) {
	const pixels = execFileSync("magick", [
		join(folder, name + ".png"), "-crop", crop, "+repage", "-resize", "448x448", "-background", "#202125", "-extent", "448x448",
		"-alpha", "off", "+dither", "-colors", "256", "-depth", "8", "rgba:-",
	]);
	if (pixels.length !== 448 * 448 * 4) throw Error(name);
	const data = execFileSync("zstd", ["-q", "-19", "--stream-size=" + pixels.length, "-c"], { input: pixels }).toString("base64");
	if (data.length > 150000) throw Error(name);
	writeFileSync(new URL(name + ".txt", output), data + "\n");
}

const storiesOnly = process.argv.includes("--stories-only");
if (!storiesOnly) image("character", "1072x1072+1060+594");
for (const file of readdirSync(new URL("../plugin/core/languages/", import.meta.url))) {
	if (!file.endsWith(".luau")) continue;
	const lang = file.slice(0, -5);
	const width = ["de", "tr"].includes(lang) ? 1360
		: ["fr", "id", "it", "pt-br", "es", "vi"].includes(lang) ? 1260
		: ["zh-cn", "zh-tw", "th", "ko"].includes(lang) ? 900 : 1100;
	image(lang + "-story", width + "x" + Math.min(width, 1000) + "+595+92");
	if (!storiesOnly) image(lang + "-play", "824x824+1464+779");
}
