// The stories of the playground and the tour in one language, by name

import { existsSync, readdirSync, readFileSync } from "node:fs";

const source = new URL("../src/", import.meta.url);

export function storiesOf(folder) {
	const path = folder === "root" ? "" : `${folder}/`;
	const examples = new URL(`playground/examples/${path}`, source);
	const tour = new URL(`content/docs/${path}getting-started/tour.mdx`, source);
	const stories = [];
	if (existsSync(examples)) {
		for (const name of readdirSync(examples).filter((file) => file.endsWith(".ink"))) {
			stories.push([name, readFileSync(new URL(name, examples), "utf8")]);
		}
	}
	if (existsSync(tour)) {
		for (const [, text] of readFileSync(tour, "utf8").matchAll(/code=\{`([^`]*)`\}/g)) {
			stories.push([`tour ${stories.filter(([name]) => name.startsWith("tour")).length + 1}`, text]);
		}
	}
	return stories;
}
