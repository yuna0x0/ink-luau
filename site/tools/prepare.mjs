// Writes the files that the site needs from the rest of the repository: the
// engine of the playground, the licences and the pages of the API reference.

import { mkdirSync, writeFileSync } from "node:fs";
import { engine } from "./engine.mjs";
import { notices } from "./notices.mjs";
import { reference } from "./reference.mjs";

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
write("src/content/docs/reference/", reference());
