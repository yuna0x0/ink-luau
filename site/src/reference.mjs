// The sidebar and overview share the same module boundaries and stable URLs.
export const referenceGroups = [
	{ label: "ink", pages: ["ink", "compiler", "story", "story-state", "ink-list", "compatibility"] },
	{ label: "InkRoblox", pages: ["server", "interaction", "stories", "client", "dialogue-view", "localisation"] },
	{ label: "site.apiTools", pages: ["studio-plugin", "ink-debugger", "roblox-ts"] },
];

export const referenceLabels = {
	ink: "site.apiModule",
	"studio-plugin": "site.apiIntegration",
};
