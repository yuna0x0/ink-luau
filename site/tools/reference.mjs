// Writes the API reference from the exported types and the comments in the
// source. Fails if a public member has no comment or a page misses a member.

import { readFileSync } from "node:fs";
import { referenceGroups, referenceLabels } from "../src/reference.mjs";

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
	const body = parts.filter(Boolean).join("\n\n").replace(/\n{3,}/g, "\n\n")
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

// Keep type/value pairs together, e.g. the Story interface and its constructor.
function declarations() {
	const source = read("modules/ink/index.d.ts").split("declare namespace ink {\n")[1].split("\n}\n")[0];
	const items = new Map();
	const entries = [...source.matchAll(/^\t(?:\/\*\*.*?\*\/\n\t)?(?:interface|const|type|function) (\w+)/gm)];
	for (const [i, match] of entries.entries()) {
		const name = match[1];
		const declaration = source.slice(match.index, entries[i + 1]?.index);
		if (!name || (!i && match.index)) throw new Error("Unrecognised TypeScript declaration: " + declaration);
		items.set(name, [...(items.get(name) ?? []), declaration.replace(/^\t/gm, "").trim()]);
	}
	const sections = [
		["Compiler", "compiler", ["Severity", "CompilerOptions", "Compiler"]],
		["Story", "story", ["Choice", "Story"]],
		["State and flows", "story-state", ["Flow", "StoryState"]],
		["Numbers and lists", "ink-list", ["TypedNumber", "int", "float", "InkListItem", "ListDefinition", "InkList"]],
		["Functions and events", "story", ["Argument", "Value", "FunctionResult", "ErrorType", "ErrorHandler", "VariableObserver", "ExternalFunction"]],
		["Compiled content", "story", ["OrderedMap", "Path", "Container"]],
		["Compatibility", "compatibility", ["Compatibility"]],
	];
	const result = sections.map(([title, slug, names]) => {
		const code = names.flatMap((name) => {
			const found = items.get(name);
			if (!items.delete(name)) throw new Error("Missing or duplicate ink." + name);
			return found;
		});
		return `## ${title}\n\n[Luau reference](../${slug}/)\n\n${block(code.join("\n\n"), "ts")}`;
	});
	if (items.size) throw new Error("Ungrouped TypeScript declarations: " + [...items.keys()].join(", "));
	return result.join("\n\n");
}

const contexts = {
	Server: "Server",
	Interaction: "Server",
	Stories: "Server",
	Client: "Client",
	DialogueView: "Client",
	Localisation: "Client",
};

const requireModule = (name) => {
	const path = contexts[name] === "Client" ? `InkRoblox:WaitForChild("${name}")` : `InkRoblox.${name}`;
	return `local InkRoblox = game:GetService("ReplicatedStorage"):WaitForChild("InkRoblox")\nlocal ${name} = require(${path})`;
};

function robloxIntro(name) {
	const side = contexts[name].toLowerCase();
	const pkg = `local packages = game:GetService("ReplicatedStorage"):WaitForChild("Packages")\nlocal InkRoblox = require(packages:WaitForChild("InkRoblox"))\nlocal ${name} = InkRoblox.${name}`;
	return [
		`Use this [InkRoblox](../../roblox/games/) module on the **${side}**.`,
		"**Studio model**", block(requireModule(name)),
		"[Wally or pesde](../../getting-started/installation/)", block(pkg),
	].join("\n\n");
}

const coreIntro = "Part of [ink](../ink/) for Luau and Roblox.";

export function reference() {
	const debuggerApi = readFunctions("modules/debugger/src/InkDebugger.luau");
	const inkPackage = JSON.parse(read("modules/ink/package.json")).name;
	const debuggerPackage = JSON.parse(read("modules/debugger/package.json")).name;
	const compiler = readFunctions("modules/ink/src/compiler/Compiler.luau");
	const story = readFunctions("modules/ink/src/Story.luau");
	const list = readFunctions("modules/ink/src/InkList.luau");
	const host = readFunctions("modules/ink/src/HostValues.luau");
	const stories = readFunctions("modules/roblox/src/Stories.luau");
	const localisation = readFunctions("modules/roblox/src/Localisation.luau");
	const robloxPage = (name, instance, description, order) => {
		const file = `modules/roblox/src/${name}.luau`;
		const functions = readFunctions(file);
		const methods = Object.entries(functions.methods).map(([method, found]) =>
			entry(method, call(`${instance}:`, method, found), describe(`${name}.${method}`, found.description) +
				(name === "Client" && method === "Choose" ? "\n\nIn a custom button handler, pass `client:Choose(choice.index, turn.id)` using the ID captured when you drew that button." : "")),
		);
		return page(
			name, description, order,
			robloxIntro(name),
			description + ". Type options as `" + name + ".Options` for a model or `InkRoblox." + (name === "DialogueView" ? "View" : name) + "Options` for a package.",
			staticEntry(functions, name, "new", "##"),
			options(file, "Options", "Options"),
			name === "Server" && [
				staticEntry(functions, name, "group", "##"),
				"Choose one server setup. Use `Server.new` for NPCs that share a story. For independent stories, call `Server.group` once. Each ID gets its own story per player. A group needs at least one story. `Main` is the starter’s first ID. You can use any valid ID in your own group.",
				block(`local Stories = require(InkRoblox.Stories)
local Interaction = require(InkRoblox.Interaction)
local root = assert(Stories.root())
local group = Server.group({
	stories = {
		Main = { story = assert(Stories.tryRead(root.Hello)) },
		Shop = { story = assert(Stories.tryRead(root.Shop)), saveVersion = 1 },
	},
})
Interaction.bind(group.Main, workspace.Noob.Torso.Talk, nil, 12)
Interaction.bind(group.Shop, workspace.Shop.Torso.Talk, nil, 12)`),
				"Use the model paths above with the two starter NPCs in a custom server script. Disable the starter server before testing. For packages, use `InkRoblox.Stories` and `InkRoblox.Interaction` directly.",
				options(file, "GroupOptions", "GroupOptions"), fields(file, "GroupStory"), fields(file, "Group"),
				"### Group saves",
				"- Set `store` once on the group. Calling `Save` on any member saves all stories in one player record. Keep the combined data within [Roblox limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits).\n- Keep IDs stable across renames. A new ID starts at the beginning. Migrate saved records before removing an ID from a persistent group. A missing story definition, an unknown format or a version mismatch blocks loading the group and preserves the old record.\n- Before switching from one story, back up your data. Set `legacyStory` to the ID of the original story, such as `Main`. The next successful save writes the grouped format. A single-story server cannot load that format.\n- Increase `saveVersion` for incompatible changes. Migrate old records separately before loading them. The version check does not convert ink paths.",
				staticEntry(functions, name, "validId", "##"),
			].join("\n\n"),
			`## Methods\n\n${methods.join("\n")}`,
			`## Types\n\n${["Turn", "Line", "Choice"].map((type) => fields("modules/roblox/src/core/Session.luau", type)).join("\n")}`,
			name === "Server" && fields("modules/roblox/src/core/Saves.luau", "Store") + "\nUse a Roblox data store or an adapter with the same atomic update and retry behaviour.",
		);
	};

	const pages = {
		"ink.md": page(
			"ink", "The functions and types of the ink module", 1,
			"The compiler and runtime share one module. In standalone Luau, require the directory containing `init.luau`.",
			block('local ink = require("./ink")'),
			"For [ink.rbxm](../../getting-started/installation/), require the ModuleScript in ReplicatedStorage.",
			block('local ink = require(game:GetService("ReplicatedStorage").ink)'),
			"The [InkRoblox model](../../roblox/games/) includes an `ink` child. With Wally or pesde, use the `ink` field on the imported InkRoblox package.",
			block('local ink = require(game:GetService("ReplicatedStorage").InkRoblox.ink)'),
			"[ink.Compatibility](../compatibility/) checks the format version of a story or save.",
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
				fields("modules/ink/src/StoryState.luau", "Choice", "Choice", ["threadAtGeneration", "originalThreadIndex"]),
				fields("modules/ink/src/ListDefinition.luau", "InkListItem"),
				fields("modules/ink/src/HostValues.luau", "TypedNumber"),
				fields("modules/ink/src/Story.luau", "ErrorType"),
				fields("modules/ink/src/Story.luau", "ErrorHandler"),
				fields("modules/ink/src/Story.luau", "VariableObserver"),
				fields("modules/ink/src/Story.luau", "ExternalFunction"),
			].join("\n")}`,
			"See also [`Compiler` and `CompilerOptions`](../compiler/), [`Story`](../story/) and [`InkList`](../ink-list/).",
		),
		"compiler.md": page(
			"Compiler", "Compiles ink source to a story", 2,
			coreIntro,
			"Created with `ink.Compiler.new(source, options)`. See [Compile a story](../../guides/compile/).",
			`## Methods\n\n${entry("Compile", call("compiler:", "Compile", compiler.methods.Compile), describe("Compile", compiler.methods.Compile.description))}`,
			`## Types\n\n${options("modules/ink/src/compiler/Source.luau", "Options", "CompilerOptions")}\n${fields("modules/ink/src/compiler/Source.luau", "Severity")}`,
		),
		"story.md": page(
			"Story", "Plays a compiled story", 3,
			coreIntro,
			"Created with `ink.Story.new(json)`, or returned by the [compiler](../compiler/). See [Play a story](../../guides/play/).",
			sections("Story", members({
				file: "modules/ink/src/Story.luau", type: "Story", instance: "story",
				hidden: ["contentAtPath", "pointerAtPath", "addWarning", "throwStoryError"],
			}), STORY),
		),
		"story-state.md": page(
			"StoryState", "The progress of a player in a story", 4,
			coreIntro,
			"The value of `story.state`. See [Save and load](../../guides/play/#save-and-load).",
			byKind(members({
				file: "modules/ink/src/StoryState.luau", type: "StoryState", instance: "state",
				hidden: ["evaluationStack", "divertedPointer", "variables"],
			})),
		),
		"ink-list.md": page(
			"InkList", "A value of an ink LIST", 5,
			coreIntro,
			"The value of a variable that holds a LIST. Created with `ink.InkList.new` or `ink.InkList.FromString`. Lists are changed in place by `AddItem` and `RemoveItem`. `#list` is the number of items, `tostring(list)` their names, and a `for` loop visits them in the order they were added.",
			byKind(members({ file: "modules/ink/src/InkList.luau", type: "InkList", instance: "list" })),
		),
		"ink-debugger.md": page(
			"InkDebugger", "Inspect story variables during Studio playtests", 21,
			"The [dialogue starter](../../roblox/studio-plugin/) connects the debugger automatically. For a custom game, choose **Project > Libraries** or install the [server package](../../getting-started/installation/). Use [InkRoblox](../server/) 0.2.0 or later.",
			"After creating your server, attach the debugger in a server script. For a package, require the server alias instead of the model below.",
			block('if game:GetService("RunService"):IsStudio() then\n\tlocal InkDebugger = require(game:GetService("ServerScriptService").InkDebugger)\n\tInkDebugger.attach(server)\nend'),
			"In Studio’s Server view, open the `Debug` folder inside the InkDebugger module. Select a variable under your player and change its Value. Choose a panel mode in **Libraries > InkDebugger > Settings** for a managed copy. A script can override the mode for one test with `InkDebugger.attach(server, \"View\")`.",
			"- **Off** keeps the server inspector available.\n- **View** shows each tester their own variables.\n- **Edit** also lets them change booleans, numbers and short single-line strings. Press Enter to apply a typed value.",
			"Changes affect the next read. Existing lines and choices stay as shown. A server with a configured story store cannot attach. If your game saves progress separately, test with disposable data.",
			"For [grouped stories](../server/#servergroup), call `InkDebugger.attachGroup(group)` once. Look under `Debug > story ID > player`. If you unlink `Main` in the starter, `Shop` keeps its folder at `Debug > Shop > player`. The starter resets each finished story for replay. To keep progress in a custom game, skip that reset.",
			...["attach", "attachGroup", "refresh", "detach"].map((name) => staticEntry(debuggerApi, "InkDebugger", name, "##")),
			"## Rojo",
			"Build the model from the repository root and place it in `ServerScriptService`. Keep the bundled panel disabled. Set the module’s `InkDebug` attribute in your project to `Off`, `View` or `Edit`. Use `InkExternal = true` for a copy managed by your build.",
			block("rojo build debugger.project.json -o InkDebugger.rbxm", "sh"),
			"## Custom tools",
			"Use `server:ObserveStory(callback)` alongside existing callbacks. Call the returned function to disconnect. Check `server:CanEditVariables(player)` before editing. It checks the state of the turn and does not grant permission to a client.",
			block('local disconnect = server:ObserveStory(function(player, turnId)\n\tif turnId then\n\t\tprint(player.Name, turnId)\n\tend\nend)'),
		),
		"interaction.md": page(
			"Interaction", "Connect an NPC prompt to a story", 16,
			robloxIntro("Interaction"),
			"Pass an existing [Server](../server/) instance. Keep the returned function to disconnect the prompt.",
			block('local unbind = Interaction.bind(server, prompt, "greet", 12)'),
			staticEntry(readFunctions("modules/roblox/src/Interaction.luau"), "Interaction", "bind", "##"),
		),
		"compatibility.md": page(
			"Compatibility", "Check known ink file formats", 17,
			coreIntro,
			"Check `inkVersion` on a compiled story or `inkSaveVersion` on a player save. This checks the version number only. Keep unknown saves intact.",
			block('local Compatibility = ink.Compatibility\nif Compatibility.story(21) then\n\tprint("Supported story format")\nend'),
			staticEntry(readFunctions("modules/ink/src/Compatibility.luau"), "Compatibility", "story", "##"),
			staticEntry(readFunctions("modules/ink/src/Compatibility.luau"), "Compatibility", "save", "##"),
		),
		"server.md": robloxPage("Server", "server", "Runs a story for every player", 11),
		"client.md": robloxPage("Client", "client", "Receives turns and sends choices", 12),
		"dialogue-view.md": robloxPage("DialogueView", "view", "Shows turns in a dialogue box", 13),
		"stories.md": page(
			"Stories", "Reads stories saved by the Studio plugin", 14,
			robloxIntro("Stories"),
			"The default folder is `ServerStorage.InkStories`. New folders carry the `InkStoriesRoot` attribute. Keep one project folder directly under `ServerStorage`. See [Studio integration](../studio-plugin/) for an Explorer selection example.",
			block('for _, project in Stories.list() do\n\tlocal json, reason = Stories.tryRead(project)\n\tprint(project.Name, if json then "Ready" else reason)\nend'),
			staticEntry(stories, "Stories", "root", "##"),
			staticEntry(stories, "Stories", "list", "##"),
			staticEntry(stories, "Stories", "locate", "##"),
			staticEntry(stories, "Stories", "inspect", "##"),
			staticEntry(stories, "Stories", "tryRead", "##"),
			staticEntry(stories, "Stories", "read", "##"),
			`## Types\n\n${options("modules/roblox/src/Stories.luau", "ProjectInfo", "ProjectInfo")}`,
		),
		"localisation.md": page(
			"Localisation", "Translates lines and choices", 15,
			robloxIntro("Localisation"),
			"See [Translations](../../roblox/translations/).",
			staticEntry(localisation, "Localisation", "getTranslator", "##"),
			staticEntry(localisation, "Localisation", "translate", "##"),
			`## Types\n\n${fields("modules/roblox/src/Localisation.luau", "Item")}`,
		),
		"roblox-ts.md": page(
			"roblox-ts", "TypeScript declarations for ink, InkRoblox and InkDebugger", 22,
			"[Install and map packages](../../roblox/roblox-ts/). Import InkDebugger only from server scripts.",
			block(`import { attach } from "${debuggerPackage}";`, "ts"),
			...["roblox", "debugger"].map((kind) => {
				const title = kind === "roblox" ? "InkRoblox" : "InkDebugger";
				return `<details>\n<summary>${title}</summary>\n\n${block(read(`modules/${kind}/index.d.ts`).trim(), "ts")}\n\n</details>`;
			}),
			"## ink",
			block(`import ink from "${inkPackage}";`, "ts"),
			declarations(),
		),
	};
	for (const name of Object.keys(contexts)) {
		const file = name.replace(/[a-z][A-Z]/g, (pair) => pair[0] + "-" + pair[1]).toLowerCase();
		const functions = readFunctions(`modules/roblox/src/${name}.luau`);
		for (const method of Object.keys(functions.statics)) {
			if (!pages[file + ".md"]?.includes(`\n${name}.${method}(`)) throw new Error(`Missing ${name}.${method}`);
		}
	}
	return pages;
}

// Match the command names shown by the installed editor, including localised titles.
function shortcuts(lang) {
	const plugin = read("plugin/Main.server.luau");
	const source = read(`plugin/core/languages/${lang.toLowerCase()}.luau`);
	const labels = Object.fromEntries([...source.matchAll(/^\s*(\w+) = "([^"]*)",/gm)].map(([, key, title]) => [key, title]));
	const open = plugin.match(/CreatePluginAction\(\s*"(\w+)",\s*Language.text\("(\w+)"\)/);
	if (!open) throw new Error("Missing editor action");
	const commands = [open, ...plugin.matchAll(/^bindCommand\("(\w+)", "(\w+)"\)/gm)];
	return commands.map(([, id, key], index) => {
		if (!labels[key]) throw new Error(`No ${lang} title for ${id}`);
		const title = (index ? "ink: " : "") + labels[key];
		return `| \`${id}\` | ${title.replaceAll("|", "\\|")} |`;
	}).join("\n");
}

export function translatedPages(pages, lang) {
	const texts = JSON.parse(read(`site/src/content/i18n/${lang}.json`));
	const t = (key) => {
		if (!texts[key]) throw new Error(`Missing ${key} in ${lang}`);
		return texts[key];
	};
	const plugin = page(
		t("site.apiIntegration"), t("site.apiStudioAbout"), 20,
		`## ${t("site.apiSaved")}`,
		t("site.apiSelection"),
		t("site.apiBundle"),
		block(`local Stories = require(script.Parent.InkRoblox.Stories)
local selected = game:GetService("Selection"):Get()[1]
local folder, file = Stories.locate(selected)
local project = folder and Stories.inspect(folder)
if project then
	print(project.name, file or project.main)
	for _, name in project.files do
		print(name)
	end
end`),
		`- [Stories](../stories/)\n- [${t("site.apiStudio")}](../../roblox/studio-plugin/)`,
		`## ${t("site.apiKeys")}`,
		t("site.apiShortcuts"),
		`| ID | ${t("site.apiAction")} |\n| --- | --- |\n${shortcuts(lang)}`,
	);
	const docs = { ...pages, "studio-plugin.md": plugin };
	const remaining = new Set(Object.keys(docs));
	const sections = referenceGroups.map(({ label, pages }) => {
		const title = label.startsWith("site.") ? t(label) : label;
		const links = pages.map((slug) => {
			const path = slug + ".md";
			if (!remaining.delete(path)) throw new Error(`Missing or duplicate reference page ${slug}`);
			const name = referenceLabels[slug] ? t(referenceLabels[slug]) : docs[path].match(/^title: (.+)$/m)[1];
			return `[${name}](../${slug}/)`;
		});
		const heading = "## " + title + "\n\n";
		if (label === "site.apiTools") {
			const descriptions = { "studio-plugin": "Studio", "ink-debugger": "Debugger", "roblox-ts": "Types" };
			const tools = links.map((link, i) => `**${link}**  \n${t("site.api" + descriptions[pages[i]] + "About")}`);
			tools.push(`**[Lune](../../guides/command-line/)**  \n${t("site.apiLuneAbout")}`);
			return heading + tools.join("\n\n");
		}
		const summary = t(label === "ink" ? "site.apiInkAbout" : "site.apiRobloxAbout");
		return heading + summary + "\n\n- " + links.join("\n- ");
	});
	if (remaining.size) throw new Error("Ungrouped reference pages: " + [...remaining].join(", "));
	return {
		"overview.md": page(t("site.reference"), t("site.reference"), 0, ...sections),
		"studio-plugin.md": plugin,
	};
}
