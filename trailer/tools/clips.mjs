// Cuts the clips of the trailer from the recordings in takes/.
import { execFileSync } from "node:child_process";
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { clips } from "../src/timeline.mjs";

const path = (name) => fileURLToPath(new URL(`../${name}`, import.meta.url));

for (const format of ["wide", "tall"]) {
	mkdirSync(path(`clips/${format}`), { recursive: true });
	for (const [name, clip] of Object.entries(clips)) {
		// The close-up of the editor is only in the wide film.
		if (!clip[format]) continue;
		const { take, from, crop, speed = 1 } = clip[format];
		// A little more than needed, so that the last frame is never missing
		const seconds = (clip.length + 0.3) * speed;
		const filters = [crop && `crop=${crop}`, `setpts=(PTS-STARTPTS)/${speed}`, "fps=60", "format=yuv420p"];
		const input = ["-ss", `${from}`, "-t", `${seconds}`, "-i", path(`takes/${take}.mov`)];
		// Every frame is a key frame, so that the browser can show any of them.
		const video = ["-c:v", "libx264", "-preset", "fast", "-crf", "14", "-g", "1", "-movflags", "+faststart"];
		execFileSync("ffmpeg", [
			"-v", "error", "-y", ...input, "-an", "-vf", filters.filter(Boolean).join(), ...video,
			path(`clips/${format}/${name}.mp4`),
		]);
		if (clip.loud) {
			execFileSync("ffmpeg", [
				"-v", "error", "-y", ...input, "-vn", "-ac", "2", "-ar", "48000", "-f", "f32le",
				path(`clips/${format}/${name}.f32`),
			]);
		}
		console.log(`${format}/${name}`);
	}
}

// The header of the editor, as large as in its close-up
execFileSync("ffmpeg", [
	"-v", "error", "-y", "-i", path("takes/editor-header.png"), "-vf", "crop=3740:298:50:304", path("clips/wide/header.png"),
]);

// The meow without the silence around it
const quiet = (limit, rest) => `silenceremove=start_periods=1:start_threshold=${limit}dB:start_silence=${rest}`;
execFileSync("ffmpeg", [
	"-v", "error", "-y", "-i", path("sounds/cat-meow.mp3"),
	"-af", `${quiet(-38, 0.01)},areverse,${quiet(-42, 0.03)},areverse`,
	"-ac", "1", "-ar", "48000", "-f", "f32le", path("clips/meow.f32"),
]);

// The cat with closed eyes
const cat = readFileSync(path("../site/src/assets/blob-cat.svg"), "utf8");
writeFileSync(path("clips/blob-cat-blink.svg"), cat.replaceAll('ry="50"', 'ry="6"'));
