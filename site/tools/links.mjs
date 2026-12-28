// Checks that the links between the pages of the built site lead somewhere, and
// that the headings have the same addresses in all languages.

import { existsSync, readdirSync, readFileSync } from "node:fs";
import { isDeepStrictEqual } from "node:util";
import { fileURLToPath } from "node:url";

import { referenceGroups } from "../src/reference.mjs";
import { languages } from "../src/languages.mjs";

const dist = new URL("../dist/", import.meta.url);
const base = process.env.SITE_URL ? new URL(process.env.SITE_URL).pathname.replace(/\/?$/, "/") : "/";
const pages = readdirSync(dist, { recursive: true })
	.map((file) => file.replaceAll("\\", "/"))
	.filter((file) => file.endsWith(".html"));
const text = new Map(pages.map((file) => [file, readFileSync(new URL(file, dist), "utf8")]));

const headings = (html) => [...html.matchAll(/<h[1-6]\b[^>]*? id="([^"]*)"/g)].map(([, id]) => id).join();

const problems = [];
const studioShots = [
	"editor", "editor-welcome", "editor-search", "editor-open", "editor-convert", "editor-starter", "editor-blocked", "editor-tour", "editor-linked", "editor-links", "editor-debug", "editor-remove", "editor-libraries", "editor-update",
];
const urls = JSON.parse(readFileSync(new URL("../src/destinations.json", import.meta.url), "utf8"));
const version = JSON.parse(readFileSync(new URL("../../package.json", import.meta.url), "utf8")).version;
const [inkPackage, robloxPackage, debuggerPackage] = ["ink", "roblox", "debugger"].map((kind) =>
	JSON.parse(readFileSync(new URL(`../../modules/${kind}/package.json`, import.meta.url), "utf8")).name,
);
if (urls.npm !== `https://www.npmjs.com/package/${inkPackage}`) problems.push("Check the npm destination");
// Compare the documented mappings with the project that tests server-only imports.
const fixture = (file) => JSON.parse(readFileSync(new URL(`../../tests/roblox-ts/${file}`, import.meta.url), "utf8"));
const { tree } = fixture("default.project.json");
const guide = readFileSync(new URL("../src/content/docs/roblox/roblox-ts.md", import.meta.url), "utf8");
const mappings = [...guide.matchAll(/^```json\n([^]*?)^```$/gm)].map(([, fields]) => JSON.parse(`{${fields}}`));
if (!isDeepStrictEqual(mappings, [
	{ typeRoots: fixture("tsconfig.json").compilerOptions.typeRoots },
	{ node_modules: tree.ReplicatedStorage.rbxts_include.node_modules },
	{ node_modules: tree.ServerScriptService.node_modules },
])) problems.push("Check the roblox-ts guide against tests/roblox-ts");
const readme = readFileSync(new URL("../../README.md", import.meta.url), "utf8");
for (const name of [inkPackage, robloxPackage, debuggerPackage]) {
	if (!readme.includes(name)) problems.push(`README is missing ${name}`);
}
const downloads = ["ink.rbxm", "InkRoblox.rbxm", "InkDebugger.rbxm"].map((file) => urls.downloads + file);
downloads.push(urls.editorDownload, urls.ferryDownload);
if (!/^https:\/\/github\.com\/yuna0x0\/ink-luau\/releases\/download\/(?:inkstudio-)?v\d+\.\d+\.\d+\/InkStudio\.rbxm$/.test(urls.editorDownload)) {
	problems.push("Use a tagged InkStudio.rbxm download");
}
const destinations = [
	urls.plugin, urls.demo, urls.wally, urls.pesde, urls.npm,
	urls.docs + "getting-started/installation/", urls.ferrySource, ...downloads,
];
for (const url of destinations) if (!readme.includes(url)) problems.push(`README is missing ${url}`);
if (!urls.downloads.endsWith("/v" + version + "/")) problems.push("Update the download version");

// Package pages link to the published domain even in local builds.
for (const folder of ["", "modules/ink/", "modules/roblox/", "modules/debugger/", "modules/cli/"]) {
	const source = new URL("../../" + folder, import.meta.url);
	const markdown = readFileSync(new URL("README.md", source), "utf8");
	const links = [...markdown.matchAll(/\]\((https:\/\/[^)\s]+)\)/g)].map(([, href]) => href);
	const manifest = new URL("package.json", source);
	if (folder && existsSync(manifest)) links.push(JSON.parse(readFileSync(manifest, "utf8")).homepage);
	for (const link of links) {
		if (!link.startsWith(urls.docs)) continue;
		const { pathname, hash } = new URL(link);
		const html = text.get(pathname.slice(1) + "index.html");
		if (!html || (hash && !html.includes(` id="${decodeURIComponent(hash.slice(1))}"`))) {
			problems.push(`${folder || "README"} links to missing documentation at ${link}`);
		}
	}
}

for (const locale of Object.keys(languages)) {
	const prefix = locale === "root" ? "" : locale + "/";
	if (!text.get(prefix + "roblox/roblox-ts/index.html")?.includes(' id="migration"')) {
		problems.push(`Missing roblox-ts migration heading for ${locale}`);
	}
	for (const [path, examples] of [
		["contributing/setup", [
			"ink.rbxm", "InkRoblox.rbxm", "InkDebugger.rbxm", "LICENSE", "THIRD-PARTY-NOTICES.md", "SHA256SUMS",
		]],
		["getting-started/installation", [`yuna0x0/ink-roblox@${version}`, `yuna0x0/ink-debugger@${version}`, "server-dependencies", "yuna0x0/ink_roblox", "yuna0x0/ink_debugger", "roblox_server_packages"]],
		["roblox/roblox-ts", [
			"@yuna0x0/ink-luau", "@yuna0x0/ink-roblox", "@yuna0x0/ink-roblox-debugger", "≥ 0.2.2",
			`npm install ${inkPackage} ${robloxPackage}`, "ServerScriptService",
			`node_modules/${inkPackage}`, `node_modules/${robloxPackage}`,
			`import ink from "${inkPackage}"`, `import { Server } from "${robloxPackage}"`,
			`npm install ${debuggerPackage}`, `node_modules/${debuggerPackage}`, `import { attach } from "${debuggerPackage}"`,
		]],
		["guides/command-line", ["yuna0x0/ink_cli", "ink-luau compile", "ink-luau strings"]],
	]) {
		const file = prefix + path + "/index.html";
		const content = (text.get(file) ?? "").replace(/<[^>]*>/g, "");
		for (const sample of examples) if (!content.includes(sample)) problems.push(`${file} is missing ${sample}`);
	}
	// Each locale must link to its own module pages, including the English fallback pages.
	const api = `${prefix}reference/`;
	const overview = text.get(api + "overview/index.html") ?? "";
	const article = overview.match(/<main\b[^]*?<\/main>/)?.[0] ?? "";
	for (const { pages } of referenceGroups) {
		for (const slug of pages) {
			const link = `href="../${slug}/"`;
			const absolute = `href="${base}${api}${slug}/"`;
			if (!article.includes(link) && !article.includes(absolute)) problems.push(`${api}overview is missing ${slug}`);
			if (!overview.includes(absolute)) problems.push(`${api}sidebar is missing ${slug}`);
		}
	}
	const plugin = text.get(api + "studio-plugin/index.html") ?? "";
	for (const action of ["InkOpen", "InkOpenProject", "InkSaveProject", "InkSaveFile", "InkCloseTab", "InkFind", "InkReplace"]) {
		if (!plugin.includes(">" + action + "<")) problems.push(`${api}studio-plugin is missing ${action}`);
	}
	for (const [path, targets, shots] of [
		["", [urls.plugin, urls.demo, urls.trailer], 2],
		["roblox/dialogue/", [], 2],
		["getting-started/installation/", [urls.wally, urls.pesde, urls.npm, ...downloads], 0],
		["roblox/roblox-ts/", [urls.npm], 0],
		["roblox/rojo/", [], 1],
		["roblox/studio-plugin/", [urls.plugin, urls.editorDownload], studioShots.length],
		["roblox/games/", [urls.demo, urls.ferryDownload, urls.ferrySource, urls.downloads + "InkRoblox.rbxm"], 0],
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
		if (path === "roblox/rojo/" && !html.includes('data-shot="editor-rojo"')) {
			problems.push(`${file} is missing editor-rojo`);
		}
		if (path === "roblox/studio-plugin/") {
			for (const shot of studioShots) {
				if (!html.includes(`data-shot="${shot}"`)) problems.push(`${file} is missing ${shot}`);
			}
			for (const id of ["install", "open-or-create-a-project", "save-and-recover-a-project"]) {
				if (!html.includes(` id="${id}"`)) problems.push(`${file} is missing #${id}`);
			}
		}
		if (targets.includes(urls.npm)) {
			const plain = html.replace(/<[^>]*>/g, "");
			if (!plain.includes(`npm install ${inkPackage}`)) problems.push(`${file} is missing the npm command`);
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
		if ((html.match(/<dialog\b(?:[^>"]|"[^"]*")*data-pagefind-ignore/g) ?? []).length !== shots) {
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
