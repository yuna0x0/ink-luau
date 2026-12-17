// Checks that the links between the pages of the built site lead somewhere, and
// that the headings have the same addresses in all languages.

import { existsSync, readdirSync, readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";

import { languages } from "../src/languages.mjs";

const dist = new URL("../dist/", import.meta.url);
const base = process.env.SITE_URL ? new URL(process.env.SITE_URL).pathname.replace(/\/?$/, "/") : "/";
const pages = readdirSync(dist, { recursive: true })
	.map((file) => file.replaceAll("\\", "/"))
	.filter((file) => file.endsWith(".html"));
const text = new Map(pages.map((file) => [file, readFileSync(new URL(file, dist), "utf8")]));

const headings = (html) => [...html.matchAll(/<h[1-6]\b[^>]*? id="([^"]*)"/g)].map(([, id]) => id).join();

const problems = [];
const urls = JSON.parse(readFileSync(new URL("../src/destinations.json", import.meta.url), "utf8"));
const readme = readFileSync(new URL("../../README.md", import.meta.url), "utf8");
const downloads = ["ink.rbxm", "InkRoblox.rbxm", "InkStudio.rbxm", "Ferry.rbxl"].map((file) => urls.downloads + file);
const destinations = [urls.plugin, urls.demo, urls.wally, urls.pesde, urls.npm, ...downloads];
for (const url of destinations) if (!readme.includes(url)) problems.push(`README is missing ${url}`);
for (const locale of Object.keys(languages)) {
	const prefix = locale === "root" ? "" : locale + "/";
	for (const [path, targets, shots] of [
		["", [urls.plugin, urls.demo, urls.trailer], 2],
		["roblox/dialogue/", [], 2],
		["getting-started/installation/", [urls.wally, urls.pesde, urls.npm, ...downloads], 0],
		["roblox/roblox-ts/", [urls.npm], 0],
		["roblox/studio-plugin/", [urls.plugin, urls.downloads + "InkStudio.rbxm"], 1],
		["roblox/games/", [urls.demo, urls.downloads + "Ferry.rbxl", urls.downloads + "InkRoblox.rbxm"], 0],
	]) {
		const file = prefix + path + "index.html";
		const html = text.get(file) ?? "";
		for (const url of targets) if (!html.includes(`href="${url}"`)) problems.push(`${file} is missing ${url}`);
		if (path === "") {
			const id = new URL(urls.trailer).searchParams.get("v");
			if (!id || !html.includes(`https://www.youtube-nocookie.com/embed/${id}?`) ||
				(html.match(/<a\b[^>]*\bdata-trailer-link\b/g) ?? []).length !== 1) {
				problems.push(`${file} should offer the trailer once`);
			}
		}
		if (path === "roblox/studio-plugin/") {
			if (!html.includes('data-shot="editor"')) problems.push(`${file} is missing the editor preview`);
			for (const id of ["install", "open-or-create-a-project", "save-and-recover-a-project"]) {
				if (!html.includes(` id="${id}"`)) problems.push(`${file} is missing #${id}`);
			}
		}
		if (targets.includes(urls.npm)) {
			const plain = html.replace(/<[^>]*>/g, "");
			if (!plain.includes("npm install @yuna0x0/ink-luau")) problems.push(`${file} is missing the npm command`);
		}
		const images = new Set([...html.matchAll(/<img [^>]*src="([^"]*\/(?:editor|game)[^"]*\.webp)"/g)].map((m) => m[1]));
		if (images.size !== shots) problems.push(`${file} has ${images.size} screenshots, expected ${shots}`);
		for (const src of images) {
			if (!html.includes(`href="${src}"`)) problems.push(`${file} has no link to ${src}`);
			const name = src.split("/").pop().split(".")[0];
			const folder = name.startsWith("editor") ? prefix : "";
			const expected = new URL(`../src/assets/screenshots/${folder}${name}.webp`, import.meta.url);
			const built = new URL(new URL(src, "https://site.test").pathname.slice(base.length), dist);
			if (!readFileSync(built).equals(readFileSync(expected))) problems.push(`${file} has the wrong ${name} image`);
		}
		if ((html.match(/<dialog\b[^>]*data-pagefind-ignore/g) ?? []).length !== shots) {
			problems.push(`${file} should have ${shots} screenshot viewers`);
		}
	}
}
let count = 0;
for (const [file, html] of text) {
	const address = new URL(base + file.replace(/index\.html$/, ""), "https://site.test");
	for (const [, href] of html.matchAll(/<a\b[^>]*?\shref="([^"]*)"/g)) {
		const target = new URL(href.replaceAll("&amp;", "&"), address);
		if (target.host !== address.host) continue;
		count++;
		if (!target.pathname.startsWith(base)) {
			problems.push(`${file}: ${href} leaves the site`);
			continue;
		}
		const path = decodeURIComponent(target.pathname.slice(base.length));
		const found = path === "" || path.endsWith("/") ? `${path}index.html` : path;
		if (!existsSync(fileURLToPath(new URL(found, dist)))) {
			problems.push(`${file}: ${href} does not exist`);
		} else if (target.hash && !text.get(found)?.includes(` id="${decodeURIComponent(target.hash.slice(1))}"`)) {
			problems.push(`${file}: ${href} has no such heading`);
		}
	}
}
for (const [file, html] of text) {
	const [folder, ...rest] = file.split("/");
	if (folder in languages && headings(html) !== headings(text.get(rest.join("/")) ?? "")) {
		problems.push(`${file}: the headings have other addresses than in English`);
	}
}
if (problems.length > 0) {
	console.error([...new Set(problems)].join("\n"));
	process.exit(1);
}
console.log(`${count} links on ${pages.length} pages lead somewhere.`);
