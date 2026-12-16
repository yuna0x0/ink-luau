// Runs the engine of the playground outside the browser. Run with the name of a
// folder, such as `ja`, to test the stories of one language.

import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { createRequire } from "node:module";
import { fileURLToPath } from "node:url";
import { runInThisContext } from "node:vm";

import { languages } from "../src/languages.mjs";
import { storiesOf } from "./stories.mjs";

const file = new URL("../public/engine/engine.js", import.meta.url);
// The web build looks for these in Node.
globalThis.self = globalThis;
globalThis.require = createRequire(import.meta.url);
globalThis.__filename = fileURLToPath(file);
globalThis.__dirname = fileURLToPath(new URL(".", file));
runInThisContext(readFileSync(file, "utf8"));
const run = self.createInkEngine();
const play = (source, steps = [], seed = 1) => run({ source, steps, seed });

const source = `VAR tickets = 2
Hello "ink" \\ 世界. # speaker: Me
* [Show a ticket]
	~ tickets--
	{tickets} left.
* [Stay]
- -> END
`;
const first = await play(source);
assert.equal(first.compiled, true);
assert.deepEqual(first.turns, [{ lines: [{ text: 'Hello "ink" 世界.', tags: ["speaker: Me"] }] }]);
assert.deepEqual(first.choices.map(({ text }) => text), ["Show a ticket", "Stay"]);
assert.deepEqual(first.variables, [{ name: "tickets", value: "2" }]);

const second = await play(source, [{ index: 1, text: "Show a ticket" }]);
assert.equal(second.turns[0].choice, "Show a ticket");
assert.equal(second.turns[1].lines[0].text, "1 left.");
assert.deepEqual(second.choices, []);

// A choice that was renamed is not made.
assert.equal((await play(source, [{ index: 1, text: "Old text" }])).turns.length, 1);

const broken = await play("Hello.\n-> nowhere\n");
assert.equal(broken.compiled, false);
assert.equal(broken.diagnostics[0].line, 2);

assert.match((await play("-> a\n=== a\nAgain.\n-> a\n")).failure, /500 lines/);

const random = "{RANDOM(1, 1000000)}\n-> END\n";
assert.deepEqual(await play(random, [], 7), await play(random, [], 7));

const large = readFileSync(new URL("../../tests/stories/cases/own-expressions/story.ink", import.meta.url), "utf8");
assert.equal((await play(large)).compiled, true);

// Every story on the site has to compile and play without a problem, also when
// the last choice is made each time. Translations have to play like the English
// story.
async function playThrough(name, text, turns) {
	const shapes = [];
	for (const pick of ["first", "last"]) {
		const steps = [];
		for (let turn = 0; turn < turns; turn++) {
			const result = await play(text, steps);
			assert.deepEqual([name, result.diagnostics, result.warnings, result.failure], [name, [], [], undefined]);
			assert.equal(result.turns.length, steps.length + 1, name);
			shapes.push(`${pick} ${turn + 1}: ${result.turns.at(-1).lines.length} lines, ${result.choices.length} choices`);
			if (result.choices.length === 0) break;
			const index = pick === "first" ? 1 : result.choices.length;
			steps.push({ index, text: result.choices[index - 1].text });
		}
	}
	return shapes;
}

const wanted = process.argv[2];
const english = new Map();
for (const [name, text] of storiesOf("root")) {
	if (!wanted) await playThrough(name, text, 12);
	english.set(name, await playThrough(name, text, 6));
}
let count = english.size;
for (const folder of Object.keys(languages)) {
	if (folder === "root" || (wanted && folder !== wanted)) continue;
	for (const [name, text] of storiesOf(folder)) {
		const label = `${folder}/${name}`;
		assert.deepEqual(await playThrough(label, text, 6), english.get(name), label);
		count++;
	}
}

console.log(`${count} stories play. The engine of the playground works.`);
