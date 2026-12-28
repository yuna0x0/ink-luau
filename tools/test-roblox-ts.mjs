// Compile a consumer against the release archives and check the server boundary.
import { execFileSync, spawnSync } from "node:child_process";
import { cpSync, mkdirSync, mkdtempSync, rmSync, symlinkSync, writeFileSync } from "node:fs";
import { resolve } from "node:path";

mkdirSync("build", { recursive: true });
const project = mkdtempSync("build/roblox-ts-");
const packs = resolve(process.argv[2] ?? project + "/packs");
const run = (cmd, args, cwd = project) => execFileSync(cmd, args, { cwd, stdio: "inherit" });
const output = resolve(process.argv[3] ?? "build/ink-roblox-ts.rbxl");
const compiler = resolve("node_modules/.bin/rbxtsc");
try {
	if (!process.argv[2]) run("python3", ["tools/check-packages.py", "--npm-only", "--output", packs], ".");
	cpSync("tests/roblox-ts", project, { recursive: true });
	cpSync("tests/data/stories.luau", `${project}/stories.luau`);
	cpSync("place", `${project}/place`, { recursive: true });
	run("npm", ["install", "--offline", "--cache", ".npm", "--ignore-scripts", "--no-audit", "--no-fund",
		...["ink", "roblox", "debugger"].map(name => resolve(packs, name + ".tgz"))]);
	// npm already populated @rbxts with the packed libraries. Link only the compiler's types.
	for (const name of ["compiler-types", "types"]) {
		const path = `node_modules/@rbxts/${name}`;
		symlinkSync(resolve(path), `${project}/${path}`, "junction");
	}
	run(compiler, []);
	run("rojo", ["build", "default.project.json", "--output", output]);
	writeFileSync(`${project}/src/client/reject.client.ts`, 'import { detach } from "@rbxts/ink-debugger";\ndetach();\n');
	const invalid = spawnSync(compiler, [], { cwd: project, encoding: "utf8" });
	if (invalid.status === 0 || !(invalid.stdout + invalid.stderr).includes("Cannot import a server file")) {
		throw Error("Expected a server import error. " + invalid.stdout + invalid.stderr);
	}
	console.log("Verified the debugger cannot be imported from client code.");
} finally {
	rmSync(project, { recursive: true, force: true });
}
