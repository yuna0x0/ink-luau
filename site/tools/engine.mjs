// The playground runs the ink library in Luau's own web build. This joins that
// build, the modules of modules/ink/src/ and the code that connects them into one script.

import { createHash } from "node:crypto";
import { existsSync, mkdirSync, readdirSync, readFileSync, writeFileSync } from "node:fs";
import { posix } from "node:path";

const VERSION = "0.750";
const SHA256 = "7077e26e299dd520add10d5015d67735697bfef94e7e6c314f0be0669b1a5f48";
const SOURCE = `https://github.com/luau-lang/luau/releases/download/${VERSION}/Luau.Web.js`;

const root = new URL("../../", import.meta.url);
const site = new URL("../", import.meta.url);

async function download() {
	const cache = new URL(`.cache/luau-${VERSION}.js`, site);
	const isExpected = (bytes) => createHash("sha256").update(bytes).digest("hex") === SHA256;
	if (existsSync(cache)) {
		const bytes = readFileSync(cache);
		if (isExpected(bytes)) return bytes.toString("utf8");
	}
	const response = await fetch(SOURCE);
	if (!response.ok) throw new Error(`${SOURCE}: ${response.status}`);
	const bytes = Buffer.from(await response.arrayBuffer());
	if (!isExpected(bytes)) throw new Error(`${SOURCE} does not have the expected checksum`);
	mkdirSync(new URL(".", cache), { recursive: true });
	writeFileSync(cache, bytes);
	return bytes.toString("utf8");
}

// The web build has no `require`, so the modules become functions in one chunk.
function library() {
	const source = new URL("modules/ink/src/", root);
	const names = readdirSync(source, { recursive: true })
		.map((file) => file.replaceAll("\\", "/"))
		.filter((file) => file.endsWith(".luau"))
		.map((file) => file.slice(0, -".luau".length))
		.sort();
	const modules = names.map((name) => {
		const text = readFileSync(new URL(`${name}.luau`, source), "utf8")
			// Comments and indentation only take memory.
			.replace(/^\s*--(?!\[).*\n/gm, "")
			.replace(/^\t+/gm, "")
			.replace(/require\("([^"]+)"\)/g, (_, path) => {
				const target = path.startsWith("@self/")
					? path.slice("@self/".length)
					: posix.join(posix.dirname(name), path);
				if (!names.includes(target)) throw new Error(`${name}: no module ${target}`);
				return `load("${target}")`;
			});
		return `modules["${name}"] = function()\n${text}\nend\n`;
	});
	return `local modules, loaded = {}, {}
local function load(name)
	if loaded[name] == nil then
		loaded[name] = modules[name]()
	end
	return loaded[name]
end
${modules.join("")}`;
}

export async function engine() {
	const read = (name) => readFileSync(new URL(`src/playground/${name}`, site), "utf8");
	const luau = await download();
	const parts = [
		`// Luau ${VERSION}, from ${SOURCE}`,
		...readFileSync(new URL("tools/luau-license.txt", site), "utf8")
			.trim()
			.split("\n")
			.map((line) => `// ${line}`.trimEnd()),
		`self.createLuau = function (Module) {\nModule.binary = () => findWasmBinary();\n${luau}\n};`,
		`self.inkLibrary = ${JSON.stringify(library())};`,
		`self.inkDriver = ${JSON.stringify(read("driver.luau"))};`,
		read("runner.js"),
	];
	return { "engine.js": parts.join("\n"), "worker.js": read("worker.js") };
}
