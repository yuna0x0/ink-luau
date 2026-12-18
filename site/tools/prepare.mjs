// Writes the files that the site needs from the rest of the repository: the
// engine of the playground, the licences and the pages of the API reference.

import { mkdirSync, writeFileSync } from "node:fs";
import { engine } from "./engine.mjs";
import { notices } from "./notices.mjs";
import { languages } from "../src/languages.mjs";
import { reference, translatedPages } from "./reference.mjs";

const site = new URL("../", import.meta.url);

const write = (directory, files) => {
	const target = new URL(directory, site);
	mkdirSync(target, { recursive: true });
	for (const [name, text] of Object.entries(files)) {
		writeFileSync(new URL(name, target), text);
	}
};

write("public/engine/", await engine());
write("public/", { "licences.txt": notices() });
const pages = reference();
write("src/content/docs/reference/", pages);
for (const [locale, { lang }] of Object.entries(languages)) {
	const path = locale === "root" ? "" : locale + "/";
	write(`src/content/docs/${path}reference/`, translatedPages(pages, lang));
}
