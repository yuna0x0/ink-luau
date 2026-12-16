// Use the name from LICENSE. Package contact details stay in the manifests.
import { readFileSync } from "node:fs";

const read = file => readFileSync(new URL("../" + file, import.meta.url), "utf8").trim();
const license = read("LICENSE");
const { author } = JSON.parse(read("package.json"));
const notices = read("THIRD-PARTY-NOTICES.md");
const permission = license.slice(license.indexOf("Permission is hereby"));
const copyright = license.match(/^Copyright .+$/m)[0];
if (!author.startsWith(copyright.split(" ").at(-1) + " <")) throw Error("Check LICENSE and package.json");

export function luauHeader(...sources) {
	const credits = [copyright];
	for (const source of sources) {
		const notice = notices.split("## " + source + "\n")[1].split("```")[1].trim();
		if (!notice.endsWith(permission)) throw Error("Check the license of " + source);
		credits.push(notice.match(/^Copyright .+$/m)[0]);
	}
	return "--[[\nink-luau | https://github.com/yuna0x0/ink-luau\nSPDX-License-Identifier: MIT\n" +
		credits.join("\n") + "\nSee LICENSE in the root of the source tree.\n]]";
}
