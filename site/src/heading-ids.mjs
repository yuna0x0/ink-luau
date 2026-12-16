// Gives the headings of a translated page the addresses of the English ones, so
// that links to them work in every language.

import { existsSync, readFileSync } from "node:fs";
import GithubSlugger from "github-slugger";

import { languages } from "./languages.mjs";

const docs = new URL("./content/docs/", import.meta.url).href;

function englishIds(fileURL) {
	if (!fileURL?.href.startsWith(docs)) return undefined;
	const [folder, ...rest] = fileURL.href.slice(docs.length).split("/");
	if (folder === "root" || !(folder in languages)) return undefined;
	const original = new URL(rest.join("/"), docs);
	if (!existsSync(original)) throw new Error(`${fileURL.pathname} has no English page`);
	const slugger = new GithubSlugger();
	const text = readFileSync(original, "utf8").replace(/^ *```[^]*?^ *```$/gm, "");
	return [...text.matchAll(/^#{2,6} (.*)$/gm)].map(([, heading]) => slugger.slug(heading.replaceAll("`", "")));
}

const plugin = ({ fileURL }) => {
	const ids = englishIds(fileURL);
	let next = 0;
	return {
		name: "english-heading-ids",
		element: {
			filter: ["h2", "h3", "h4", "h5", "h6"],
			visit(node, context) {
				const id = ids?.[next++];
				if (id) context.setProperty(node, "id", id);
			},
		},
	};
};

export const headingIds = () => ({
	name: "english-heading-ids",
	hooks: {
		"astro:config:setup": ({ config }) => {
			// Before Starlight's plugin, which adds links to the headings
			config.markdown.processor.options.hastPlugins.unshift(plugin);
		},
	},
});
