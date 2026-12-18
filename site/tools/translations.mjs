// Compares the translated pages, texts and stories with the English ones.
// Run with the name of a folder, such as `ja`, to check one language.

import { existsSync, readdirSync, readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";

import { languages } from "../src/languages.mjs";
import { storiesOf } from "./stories.mjs";

const source = new URL("../src/", import.meta.url);
const docs = new URL("content/docs/", source);
const read = (file, base) => readFileSync(new URL(file, base), "utf8");
const wanted = process.argv[2];
const problems = [];

const pagesOf = (directory) =>
	readdirSync(directory, { recursive: true })
		.map((file) => file.replaceAll("\\", "/"))
		.filter((file) => /\.mdx?$/.test(file));
const translatedReference = new Set(["reference/overview.md", "reference/studio-plugin.md"]);
const pages = pagesOf(docs).filter((file) => !(file.split("/")[0] in languages) && (!file.startsWith("reference/") || translatedReference.has(file)));

// What has to be the same in all languages
function shape(text) {
	const codes = [];
	const [, matter, body] = text.match(/^---\n([^]*?)\n---\n([^]*)$/);
	const prose = body
		// The stories of the playground are compared by playing them.
		.replace(/code=\{`[^`]*`\}/g, "")
		.replace(/^( *)```(\w*)\n([^]*?)^\1```$/gm, (_, _indent, language, code) => {
			const comment = { luau: /--.*$/gm, ink: /\/\/.*$/gm }[language];
			codes.push(language + "\n" + (comment ? code.replace(comment, "") : code));
			return "";
		});
	const unique = (pattern) => [...new Set([...prose.matchAll(pattern)].map(([, found]) => found))].sort();
	return {
		"front matter": [...matter.matchAll(/^( *(?:- )?\w+):|^ +(?:order|link|icon|tag|variant): (.*)$/gm)].map(([all]) => all),
		"code blocks": codes,
		headings: [...prose.matchAll(/^(#+) /gm)].map(([, level]) => level),
		links: unique(/\]\(([^)\s]+)\)/g),
		"inline code": unique(/`([^`\n]+)`/g),
		"table rows": prose.split("\n").filter((line) => line.startsWith("|")).length,
		"list items": prose.split("\n").filter((line) => /^\s*(?:[-*]|\d+\.) /.test(line)).length,
		components: [...prose.matchAll(/<\/?([A-Z]\w+)/g)].map(([tag]) => tag),
		imports: prose.split("\n").filter((line) => line.startsWith("import ")).map((line) => line.replace(/examples\/[\w-]+\/(?=\w+\.ink)/, "examples/")),
	};
}

const english = JSON.parse(read("content/i18n/en.json", source));
const placeholders = (text) => [...text.matchAll(/\{\w+\}|\[[A-Z_]+\]/g)].map(([found]) => found).sort().join();

for (const [folder, { lang }] of Object.entries(languages)) {
	if (folder === "root" || (wanted && wanted !== folder)) continue;
	const complain = (message) => problems.push(`${folder}: ${message}`);

	const textFile = new URL(`content/i18n/${lang}.json`, source);
	const texts = existsSync(textFile) ? JSON.parse(readFileSync(textFile, "utf8")) : {};
	for (const key of new Set([...Object.keys(english), ...Object.keys(texts)])) {
		if (!(key in english)) complain(`${lang}.json has an unknown text ${key}`);
		else if (!texts[key]) complain(`${lang}.json has no ${key}`);
		else if (placeholders(texts[key]) !== placeholders(english[key])) complain(`${lang}.json: values of ${key}`);
	}

	const directory = new URL(`${folder}/`, docs);
	const translated = existsSync(directory) ? pagesOf(directory) : [];
	for (const file of translated) if (!pages.includes(file)) complain(`${file} has no English page`);
	for (const file of pages) {
		if (!translated.includes(file)) {
			complain(`no ${file}`);
			continue;
		}
		const text = read(file, directory);
		const expected = shape(read(file, docs));
		for (const [part, found] of Object.entries(shape(text))) {
			const wants = expected[part];
			if (JSON.stringify(found) === JSON.stringify(wants)) continue;
			const missing = Array.isArray(wants) ? wants.filter((one) => !found.includes(one)) : [wants];
			const extra = Array.isArray(found) ? found.filter((one) => !wants.includes(one)) : [found];
			complain(`${file}: ${part} differ. Missing: ${JSON.stringify(missing)}. Not in English: ${JSON.stringify(extra)}`);
		}
		if (text.includes("—")) complain(`${file}: has an em-dash`);
	}

	const names = storiesOf("root").map(([name]) => name);
	const found = storiesOf(folder).map(([name]) => name);
	for (const name of names) if (!found.includes(name)) complain(`no story ${name}`);
}

if (problems.length > 0) {
	console.error(problems.join("\n"));
	process.exit(1);
}
console.log(`${pages.length} pages have the same structure in ${wanted ?? "all languages"}.`);
