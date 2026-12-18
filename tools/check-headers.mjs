// Run from the repository root before packaging.
import { execFileSync } from "node:child_process";
import { readFileSync, existsSync } from "node:fs";
import { luauHeader } from "./luau-header.mjs";

const files = execFileSync("git", ["ls-files", "-z", "--cached", "--others", "--exclude-standard", "*.luau"],
	{ encoding: "utf8" }).split("\0").filter(file => file && existsSync(file));
if (!files.includes("modules/ink/src/init.luau")) throw Error("Run the header check at the root of the ink-luau Git checkout");
const project = luauHeader();
const port = luauHeader("ink");
const fixtures = luauHeader("ink", "ink-proof");
if (readFileSync("tools/reference/fixture-header.txt", "utf8").trim() !== fixtures) {
	throw Error("Check the reference fixture license template");
}
for (const file of files) {
	const source = readFileSync(file, "utf8").replace(/^(?:--!.*\n)*\s*/, "");
	const expected = file.startsWith("tests/data/") ? fixtures :
		file.startsWith("modules/ink/src/") || file === "tests/api.luau" ? port : project;
	if (!source.startsWith(expected + "\n")) throw Error("Check the license in " + file);
}
console.log("Checked " + files.length + " Luau headers");
