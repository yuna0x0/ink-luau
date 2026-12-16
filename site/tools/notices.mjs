// The licences of everything that the site sends to a browser

import { existsSync, readdirSync, readFileSync } from "node:fs";

const PACKAGES = [
	"@astrojs/starlight",
	"@codemirror/autocomplete",
	"@codemirror/commands",
	"@codemirror/language",
	"@codemirror/lint",
	"@codemirror/search",
	"@codemirror/state",
	"@codemirror/view",
	"@expressive-code/core",
	"@fontsource-variable/inter",
	"@fontsource-variable/jetbrains-mono",
	"@lezer/common",
	"@lezer/highlight",
	"@lezer/lr",
	"@marijn/find-cluster-break",
	"@pagefind/default-ui",
	"@panzoom/panzoom",
	"astro",
	"codemirror",
	"crelt",
	"lz-string",
	"style-mod",
	"w3c-keyname",
];

// Packages that do not contain their licence
const MISSING = { "@pagefind/default-ui": "pagefind-license.txt" };

const root = new URL("../../", import.meta.url);
const modules = new URL("../node_modules/", import.meta.url);

export function notices() {
	const project = readFileSync(new URL("LICENSE", root), "utf8").trim();
	const others = readFileSync(new URL("THIRD-PARTY-NOTICES.md", root), "utf8").trim();
	const packages = PACKAGES.map((name) => {
		const folder = [new URL(`${name}/`, modules), new URL(`.pnpm/node_modules/${name}/`, modules)].find(
			(url) => existsSync(url),
		);
		if (!folder) throw new Error(`${name} is not installed`);
		const { version } = JSON.parse(readFileSync(new URL("package.json", folder), "utf8"));
		const file = readdirSync(folder).find((entry) => /^(?:MIT-)?licen[cs]e/i.test(entry));
		if (!file && !MISSING[name]) throw new Error(`${name} has no licence file`);
		const licence = file ? new URL(file, folder) : new URL(MISSING[name], import.meta.url);
		return `## ${name} ${version}\n\n${readFileSync(licence, "utf8").trim()}`;
	});
	return `# ink-luau\n\n${project}\n\n${others}\n\n${packages.join("\n\n")}\n`;
}
