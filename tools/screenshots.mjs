// Turns window captures of Roblox Studio into the WebP images of the README and
// the documentation.
//
//   node tools/screenshots.mjs FOLDER
//
// FOLDER holds PNG files of a window at two pixels per point, taken with
// `screencapture -x -o -l WINDOW`.
import { execFileSync } from "node:child_process";
import { existsSync, mkdtempSync, rmSync, statSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { fileURLToPath } from "node:url";

const folder = process.argv[2];
const output = fileURLToPath(new URL("../site/src/assets/screenshots/", import.meta.url));

// `crop` is width, height, x and y. `radius` rounds the corners of a device.
const images = [
	{ from: "editor-play", to: "editor" },
	{ from: "editor-welcome", to: "editor-welcome" },
	{ from: "editor-open", to: "editor-open" },
	{ from: "editor-project", to: "editor-project" },
	{ from: "editor-state", to: "editor-state" },
	{ from: "editor-suggest", to: "editor-suggestion" },
	{ from: "editor-files", to: "editor-files" },
	{ from: "editor-search", to: "editor-search" },
	{ from: "game-choices", to: "game", crop: [2260, 1264, 9, 395], photo: true },
	{ from: "phone-tall", to: "game-phone", crop: [576, 1200, 852, 421], radius: 112, photo: true },
];

const temporary = mkdtempSync(join(tmpdir(), "screenshots-"));
for (const { from, to, crop, radius, photo } of images) {
	const source = join(folder, `${from}.png`);
	if (!existsSync(source)) {
		console.log(`${from}.png is missing`);
		continue;
	}
	const clean = join(temporary, `${to}.png`);
	const steps = [source, "-strip"];
	if (crop) {
		const [width, height, x, y] = crop;
		steps.push("-crop", `${width}x${height}+${x}+${y}`, "+repage");
		if (radius) {
			const shape = `roundrectangle 0,0 ${width - 1},${height - 1} ${radius},${radius}`;
			steps.push("(", "-size", `${width}x${height}`, "xc:none", "-fill", "white", "-draw", shape, ")");
			steps.push("-compose", "DstIn", "-composite");
		}
	}
	execFileSync("magick", [...steps, `PNG32:${clean}`], { stdio: ["ignore", "ignore", "ignore"] });
	const target = join(output, `${to}.webp`);
	const quality = photo ? ["-q", "90", "-sharp_yuv"] : ["-lossless", "-z", "9"];
	execFileSync("cwebp", ["-quiet", ...quality, clean, "-o", target]);
	console.log(`${to}.webp ${Math.round(statSync(target).size / 1024)} KB`);
}
rmSync(temporary, { recursive: true });
