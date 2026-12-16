// Renders the trailer and joins it with the sound.
//
//   node tools/render.mjs wide|tall [FPS FROM TO]
//
// With a frame rate and a range in seconds, it writes small pictures for a
// check and no video.
import { execFileSync } from "node:child_process";
import { existsSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import puppeteer from "puppeteer-core";
import { createServer } from "vite";
import { length } from "../src/timeline.mjs";

const path = (name) => fileURLToPath(new URL(`../${name}`, import.meta.url));
const [format, ...check] = process.argv.slice(2);
const [fps, from, to] = check.map(Number);
const draft = check.length > 0;
// Motion Canvas saves the settings of a draft in this file, so it is restored.
const metaFile = path(`src/${format}.meta`);
const meta = readFileSync(metaFile, "utf8");
const { rendering } = JSON.parse(meta);

rmSync(path(`output/${format}`), { recursive: true, force: true });
const settings = {
	name: "draft",
	enforce: "pre",
	transform(code, id) {
		if (!draft || !id.split("?")[0].endsWith(".meta")) return;
		const meta = JSON.parse(code);
		if (!meta.rendering) return;
		meta.shared.range = [from, to];
		Object.assign(meta.rendering, { fps, resolutionScale: 0.5 });
		return JSON.stringify(meta);
	},
};
const server = await createServer({ root: path("."), server: { port: 9123 }, logLevel: "warn", plugins: [settings] });
await server.listen();
// The installed Chrome, or the browser in CHROME, with an empty profile
const { CHROME } = process.env;
const browser = await puppeteer.launch({
	...(CHROME ? { executablePath: CHROME } : { channel: "chrome" }),
	args: ["--autoplay-policy=no-user-gesture-required"],
	protocolTimeout: 0,
});
try {
	const page = await browser.newPage();
	page.on("pageerror", (error) => console.error(error.message ?? error));
	page.on("console", (message) => message.type() === "error" && console.error(message.text()));
	const last = draft ? Math.round(to * fps) - 1 : length * rendering.fps - 1;
	await page.goto(`http://localhost:9123/src/${format}?render`);
	const file = (frame) => path(`output/${format}/${String(frame).padStart(6, "0")}.jpeg`);
	let shown = 0;
	const begin = Date.now();
	while (!existsSync(file(last))) {
		await new Promise((resolve) => setTimeout(resolve, 500));
		const title = await page.title();
		if (Date.now() - shown > 15000) {
			console.log(`${Math.round((Date.now() - begin) / 1000)} s: ${title}`);
			shown = Date.now();
		}
	}
	await new Promise((resolve) => setTimeout(resolve, 1000));
} finally {
	await browser.close();
	await server.close();
	writeFileSync(metaFile, meta);
}

if (!draft) {
	execFileSync("ffmpeg", [
		"-v", "error", "-y", "-framerate", `${rendering.fps}`, "-i", `${path(`output/${format}`)}/%06d.jpeg`,
		"-i", path(`output/${format}.wav`),
		// The loudness that YouTube plays at
		"-af", "loudnorm=I=-14:TP=-1.5:LRA=11", "-ar", "48000", "-c:a", "aac", "-b:a", "320k",
		"-vf", "scale=in_color_matrix=bt601:in_range=pc:out_color_matrix=bt709:out_range=tv:flags=lanczos+accurate_rnd+full_chroma_int,format=yuv420p",
		"-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709",
		"-c:v", "libx264", "-preset", "slow", "-crf", "16", "-movflags", "+faststart", "-t", `${length}`,
		path(`output/ink-luau-trailer-${format}.mp4`),
	]);
	console.log(`output/ink-luau-trailer-${format}.mp4`);
}
