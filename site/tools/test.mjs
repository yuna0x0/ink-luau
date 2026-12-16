// Runs the engine of the playground outside the browser.

import assert from "node:assert/strict";
import { readdirSync, readFileSync } from "node:fs";
import { createRequire } from "node:module";
import { fileURLToPath } from "node:url";
import { runInThisContext } from "node:vm";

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
// the last choice is made each time.
const examples = new URL("../src/playground/examples/", import.meta.url);
const tour = readFileSync(new URL("../src/content/docs/getting-started/tour.mdx", import.meta.url), "utf8");
const stories = [
	...readdirSync(examples).map((name) => [name, readFileSync(new URL(name, examples), "utf8")]),
	...[...tour.matchAll(/code=\{`([^`]*)`\}/g)].map(([, text], at) => [`tour ${at + 1}`, text]),
];
for (const [name, text] of stories) {
	for (const pick of ["first", "last"]) {
		const steps = [];
		for (let turn = 0; turn < 12; turn++) {
			const result = await play(text, steps);
			assert.deepEqual([name, result.diagnostics, result.warnings, result.failure], [name, [], [], undefined]);
			assert.equal(result.turns.length, steps.length + 1, name);
			if (result.choices.length === 0) break;
			const index = pick === "first" ? 1 : result.choices.length;
			steps.push({ index, text: result.choices[index - 1].text });
		}
	}
}

console.log(`${stories.length} stories play. The engine of the playground works.`);
