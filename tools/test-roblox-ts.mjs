// Build a separate game against the packed module, including its declarations.
import { execSync } from "node:child_process";
import { cpSync, mkdirSync, mkdtempSync, rmSync, symlinkSync } from "node:fs";
import { resolve } from "node:path";

mkdirSync("build", { recursive: true });
const project = mkdtempSync("build/roblox-ts-");
const run = (command, cwd = project) => execSync(command, { cwd, stdio: "inherit" });

try {
	cpSync("tests/roblox-ts", project, { recursive: true });
	cpSync("tests/data/stories.luau", `${project}/stories.luau`);
	cpSync("place", `${project}/place`, { recursive: true });
	run(`pnpm pack --out ${project}/ink.tgz`, ".");
	run("npm install --offline --cache .npm --ignore-scripts --no-audit --no-fund ./ink.tgz");
	symlinkSync(resolve("node_modules/@rbxts"), `${project}/node_modules/@rbxts`, "junction");
	run("rbxtsc");
	run("rojo build default.project.json --output ../ink-roblox-ts.rbxl");
} finally {
	rmSync(project, { recursive: true, force: true });
}
