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
