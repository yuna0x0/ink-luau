// Exports the SVG sources in assets/branding to build/branding/export.
// Needs rsvg-convert (librsvg), cwebp (libwebp) and magick (ImageMagick):
// `node tools/branding.mjs`.

import { execFileSync } from "node:child_process";
import { mkdirSync, rmSync } from "node:fs";
import { fileURLToPath } from "node:url";

const path = (name) => fileURLToPath(new URL(`../${name}`, import.meta.url));
const out = path("build/branding/export");
mkdirSync(out, { recursive: true });

const png = (name, width, file = `${out}/${name}.png`) => {
	const source = path(`assets/branding/${name}.svg`);
	execFileSync("rsvg-convert", ["-w", String(width), source, "-o", file]);
	return file;
};

// Lossless, 3840 pixels wide.
for (const name of ["full-logo-dark", "full-logo-light", "social-preview"]) {
	const temporary = png(`ink-luau-${name}`, 3840, `${out}/temporary.png`);
	const webp = `${out}/ink-luau-${name}.webp`;
	execFileSync("cwebp", ["-quiet", "-lossless", "-z", "9", temporary, "-o", webp]);
	rmSync(temporary);
}

// GitHub's social preview takes PNG, JPG or GIF below 1 MB, not WebP.
const preview = png("ink-luau-social-preview", 2560);
execFileSync("magick", [preview, "-strip", "+dither", "-colors", "64", `PNG8:${preview}`]);

// The images uploaded to Roblox for the ribbon button.
png("ink-luau-icon-dark", 128);
png("ink-luau-icon-light", 128);
