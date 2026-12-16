// Writes the API reference from the exported types and the comments in the
// source. Fails if a public member has no comment or a page misses a member.

import { readFileSync } from "node:fs";

const root = new URL("../../", import.meta.url);
const read = (file) => readFileSync(new URL(file, root), "utf8");

// Reading ---------------------------------------------------------------------

const comment = (lines) =>
	lines
		.join("\n")
		.replace(/\n(?!\n)/g, " ")
		.trim();

// Modules are named in the source, but users see the types of one module.
const clean = (type) =>
	type
		.replace(/\b(?:Story|StoryState|Session|Source|Saves|ListDefinitions?|OrderedMap|VariablesState|Path)\.(?=[A-Z])/g, "")
		.replace(/\s+/g, " ")
		.replace(/([({]) (?=\S)/g, (_, bracket) => (bracket === "(" ? "(" : "{ "))
		.replace(/,? \)/g, ")")
		.replace(/, \}/g, " }")
		.trim();

// The position after the bracket that closes the one at `start`
function closing(text, start) {
	let depth = 0;
	for (let at = start; at < text.length; at++) {
		if ("({".includes(text[at])) depth++;
		else if (")}".includes(text[at]) && --depth === 0) return at + 1;
	}
	throw new Error("Unclosed bracket");
}

const commentBefore = (text, at) => {
	const lines = text.slice(0, at).split("\n").slice(0, -1);
	const found = [];
	while (/^\s*-- /.test(lines.at(-1) ?? "")) found.unshift(lines.pop().replace(/^\s*-- ?/, ""));
	return comment(found);
};

function readType(file, name) {
	const text = read(file);
	const at = text.search(new RegExp(`^export type ${name} =`, "m"));
	if (at < 0) throw new Error(`${file}: no type ${name}`);
	const start = text.indexOf("=", at) + 1;
	const description = commentBefore(text, at);
	if (!/^\s*\{\n/.test(text.slice(start))) {
		const end = text.slice(start).search(/\n(?=\n|export|type|local|--)/) + start;
		return { description, type: clean(text.slice(start, end)), members: [] };
	}
	const body = text.slice(text.indexOf("\n", start) + 1, closing(text, text.indexOf("{", start)) - 1);
	const members = [];
	let notes = [];
	let entry = "";
	for (const line of body.split("\n")) {
		if (!entry && /^\s*--/.test(line)) {
			notes.push(line.replace(/^\s*-- ?/, ""));
			continue;
		}
		if (!entry && !line.trim()) {
			notes = [];
			continue;
		}
		entry += `${line}\n`;
		const depth = [...entry.replaceAll("->", "")].reduce(
			(sum, c) => sum + ("({".includes(c) ? 1 : ")}".includes(c) ? -1 : 0),
			0,
		);
		if (depth === 0 && /,\s*$/.test(entry)) {
			const [, access, member, type] = entry.match(/^\s*(read )?(\w+):\s*([\s\S]*?),\s*$/);
			members.push({
				name: member,
				type: clean(type),
				readonly: Boolean(access),
				description: comment(notes),
			});
			notes = [];
			entry = "";
		}
	}
	return { description, type: undefined, members };
}

// Functions of a module by name: `function methods.Name(` and others
function readFunctions(file) {
	const text = read(file);
	const functions = { methods: {}, getters: {}, statics: {} };
	for (const match of text.matchAll(/^function (\w+)\.(\w+)(?=\()/gm)) {
		const open = match.index + match[0].length;
		const end = closing(text, open);
		const result = text.slice(end).match(/^(?::([^\n]*))?\n/);
		const parameters = clean(text.slice(open + 1, end - 1)).replace(/^self: \w+(, )?/, "").replace(/,$/, "");
		const target = functions[match[1]] ?? functions.statics;
		target[match[2]] = {
			parameters,
			result: result?.[1] ? clean(result[1]) : "",
			description: commentBefore(text, match.index),
		};
	}
	return functions;
}

// Writing ---------------------------------------------------------------------

const describe = (what, text) => {
	if (!text) throw new Error(`${what} has no comment`);
	const sentence = text[0].toUpperCase() + text.slice(1);
	return /[.?!:`)]$/.test(sentence) && !/`$/.test(sentence) ? sentence : `${sentence}.`;
};

const block = (code, language = "luau") => `\`\`\`${language}\n${code}\n\`\`\``;

const entry = (title, code, text, level = "###") => `${level} ${title}\n\n${block(code)}\n\n${text}\n`;

const call = (prefix, name, { parameters, result }) =>
	`${prefix}${name}(${parameters})${result ? `: ${result}` : ""}`;

const staticEntry = (functions, module, name, level) => {
	const found = functions.statics[name];
	if (!found) throw new Error(`${module}.${name} not found`);
	return entry(`${module}.${name}`, call(`${module}.`, name, found), describe(`${module}.${name}`, found.description), level);
};

// All members of a type, with the comments of the functions behind them
function members({ file, type, instance, hidden = [] }) {
	const { members: found } = readType(file, type);
	const functions = readFunctions(file);
	return found
		.filter(({ name }) => !name.startsWith("_") && !hidden.includes(name))
		.map((member) => {
			const what = `${type}.${member.name}`;
			const method = functions.methods[member.name];
			if (method) {
				return {
					name: member.name,
					kind: "Methods",
					text: entry(member.name, call(`${instance}:`, member.name, method), describe(what, method.description)),
				};
			}
			const getter = functions.getters[member.name];
			const description = getter ? getter.description : member.description;
			return {
				name: member.name,
				kind: "Properties",
				text: entry(
					member.name,
					`${instance}.${member.name}: ${member.type}`,
					describe(what, description) + (member.readonly && member.name !== "variablesState" ? " Read-only." : ""),
				),
			};
		});
}

// Puts members into sections. Every member has to be in one.
function sections(type, list, groups) {
	const left = new Map(list.map((member) => [member.name, member]));
	const text = Object.entries(groups).map(([title, names]) => {
		const entries = names.map((name) => {
			const member = left.get(name);
			if (!member) throw new Error(`${type}.${name} is listed but not found`);
			left.delete(name);
			return member.text;
		});
		return `## ${title}\n\n${entries.join("\n")}`;
	});
	if (left.size > 0) throw new Error(`${type}: no section for ${[...left.keys()].join(", ")}`);
	return text.join("\n");
}

const byKind = (list) =>
	["Properties", "Methods"]
		.filter((kind) => list.some((member) => member.kind === kind))
		.map((kind) => `## ${kind}\n\n${list.filter((member) => member.kind === kind).map(({ text }) => text).join("\n")}`)
		.join("\n");

// A table-like type as a list of its fields
function fields(file, type, title = type, hidden = []) {
	const { members: found, description, type: alias } = readType(file, type);
	const intro = description ? `${describe(type, description)}\n\n` : "";
	if (alias) return `### ${title}\n\n${block(`type ${title} = ${alias}`)}\n\n${intro}`;
	const lines = found
		.filter(({ name }) => !name.startsWith("_") && !hidden.includes(name))
		.map((member) => `- \`${member.name}: ${member.type}\`${member.description ? `<br/>${describe(`${type}.${member.name}`, member.description)}` : ""}`);
	return `### ${title}\n\n${intro}${lines.join("\n")}\n`;
}

const options = (file, type, title) => {
	for (const member of readType(file, type).members) describe(`${title}.${member.name}`, member.description);
	return fields(file, type, title);
};

// Long API names can break at member and word boundaries without changing copied text.
const page = (title, description, order, ...parts) => {
	const body = parts.join("\n\n").replace(/\n{3,}/g, "\n\n")
		.replace(/^#{2,3} [\w.]{15,}$/gm, (heading) => heading.replace(/\.|[a-z](?=[A-Z])/g, "$&<wbr>"));
	return `---\ntitle: ${title}\ndescription: ${description}\nsidebar:\n  order: ${order}\neditUrl: false\n---\n\n${body}\n`;
};

// Pages -----------------------------------------------------------------------

const STORY = {
	Playing: [
		"canContinue", "Continue", "ContinueMaximally", "ContinueAsync", "asyncContinueComplete",
		"currentText", "currentTags", "currentChoices", "ChooseChoiceIndex",
	],
	Moving: ["ChoosePathString", "ResetState", "ResetCallstack"],
	Variables: ["variablesState", "ObserveVariable", "ObserveVariables", "RemoveVariableObserver"],
	Functions: [
		"EvaluateFunction", "HasFunction", "BindExternalFunction", "UnbindExternalFunction",
		"ValidateExternalBindings", "allowExternalFunctionFallbacks",
	],
	Tags: ["globalTags", "TagsForContentAtPath"],
	Saving: ["state", "CopyStateForBackgroundThreadSave", "BackgroundSaveComplete"],
	Flows: [
		"SwitchFlow", "SwitchToDefaultFlow", "RemoveFlow", "currentFlowName",
		"currentFlowIsDefaultFlow", "aliveFlowNames",
	],
	Errors: ["onError", "hasError", "hasWarning", "currentErrors", "currentWarnings"],
	Events: [
		"onDidContinue", "onMakeChoice", "onChoosePathString", "onEvaluateFunction",
		"onCompleteEvaluateFunction",
	],
	"Compiled story": ["ToJson", "BuildStringOfHierarchy", "listDefinitions", "mainContentContainer"],
};

export function reference() {
	const compiler = readFunctions("src/compiler/Compiler.luau");
	const story = readFunctions("src/Story.luau");
	const list = readFunctions("src/InkList.luau");
	const host = readFunctions("src/HostValues.luau");
	const stories = readFunctions("roblox/Stories.luau");
	const localisation = readFunctions("roblox/Localisation.luau");
	const robloxPage = (name, instance, description, order, types) => {
		const file = `roblox/${name}.luau`;
		const functions = readFunctions(file);
		const methods = Object.entries(functions.methods).map(([method, found]) =>
			entry(method, call(`${instance}:`, method, found), describe(`${name}.${method}`, found.description)),
		);
		return page(
			name, description, order,
			staticEntry(functions, name, "new", "##"),
			options(file, "Options", "Options"),
			`## Methods\n\n${methods.join("\n")}`,
			types && `## Types\n\n${["Turn", "Line", "Choice"].map((type) => fields("roblox/core/Session.luau", type)).join("\n")}`,
		);
	};

	return {
		"ink.md": page(
			"ink", "The functions and types of the ink module", 1,
			"The module that `require` returns. It contains the compiler and the runtime.",
			block('local ink = require("./ink")'),
			`## Functions\n\n${[
				staticEntry(compiler, "Compiler", "new").replace("Options?", "CompilerOptions?"),
				staticEntry(story, "Story", "new"),
				staticEntry(list, "InkList", "new"),
				staticEntry(list, "InkList", "FromString"),
				staticEntry(list, "InkList", "is"),
				staticEntry(host, "ink", "float").replaceAll("ink.ink.", "ink."),
				staticEntry(host, "ink", "int"),
			].join("\n").replace(/^(### |)(Compiler|Story|InkList)\./gm, "$1ink.$2.")}`,
			`## Types\n\n${[
				fields("src/StoryState.luau", "Choice", "Choice", ["threadAtGeneration", "originalThreadIndex"]),
				fields("src/ListDefinition.luau", "InkListItem"),
				fields("src/HostValues.luau", "TypedNumber"),
				fields("src/Story.luau", "ErrorType"),
				fields("src/Story.luau", "ErrorHandler"),
				fields("src/Story.luau", "VariableObserver"),
				fields("src/Story.luau", "ExternalFunction"),
			].join("\n")}`,
			"See also [`Compiler` and `CompilerOptions`](../compiler/), [`Story`](../story/) and [`InkList`](../ink-list/).",
		),
		"compiler.md": page(
			"Compiler", "Compiles ink source to a story", 2,
			"Created with `ink.Compiler.new(source, options)`. See [Compile a story](../../guides/compile/).",
			`## Methods\n\n${entry("Compile", call("compiler:", "Compile", compiler.methods.Compile), describe("Compile", compiler.methods.Compile.description))}`,
			`## Types\n\n${options("src/compiler/Source.luau", "Options", "CompilerOptions")}\n${fields("src/compiler/Source.luau", "Severity")}`,
		),
		"story.md": page(
			"Story", "Plays a compiled story", 3,
			"Created with `ink.Story.new(json)`, or returned by the [compiler](../compiler/). See [Play a story](../../guides/play/).",
			sections("Story", members({
				file: "src/Story.luau", type: "Story", instance: "story",
				hidden: ["contentAtPath", "pointerAtPath", "addWarning", "throwStoryError"],
			}), STORY),
		),
		"story-state.md": page(
			"StoryState", "The progress of a player in a story", 4,
			"The value of `story.state`. See [Save and load](../../guides/play/#save-and-load).",
			byKind(members({
				file: "src/StoryState.luau", type: "StoryState", instance: "state",
				hidden: ["evaluationStack", "divertedPointer", "variables"],
			})),
		),
		"ink-list.md": page(
			"InkList", "A value of an ink LIST", 5,
			"The value of a variable that holds a LIST. Created with `ink.InkList.new` or `ink.InkList.FromString`. Lists are changed in place by `AddItem` and `RemoveItem`. `#list` is the number of items, `tostring(list)` their names, and a `for` loop visits them in the order they were added.",
			byKind(members({ file: "src/InkList.luau", type: "InkList", instance: "list" })),
		),
		"server.md": robloxPage("Server", "server", "Runs a story for every player", 11, true),
		"client.md": robloxPage("Client", "client", "Receives turns and sends choices", 12, true),
		"dialogue-view.md": robloxPage("DialogueView", "view", "Shows turns in a dialogue box", 13),
		"stories.md": page(
			"Stories", "Reads stories saved by the Studio plugin", 14,
			staticEntry(stories, "Stories", "read", "##"),
		),
		"localisation.md": page(
			"Localisation", "Translates lines and choices", 15,
			"See [Translations](../../roblox/translations/).",
			staticEntry(localisation, "Localisation", "getTranslator", "##"),
			staticEntry(localisation, "Localisation", "translate", "##"),
			`## Types\n\n${fields("roblox/Localisation.luau", "Item")}`,
		),
		"roblox-ts.md": page(
			"roblox-ts", "The TypeScript declarations of the ink module", 21,
			"The declarations in the npm package `@yuna0x0/ink-luau`. They cover the compiler and the runtime. The descriptions on the pages of the Luau API apply. See [roblox-ts](../../roblox/roblox-ts/) for the setup.",
			block(read("index.d.ts").trim(), "ts"),
		),
	};
}
