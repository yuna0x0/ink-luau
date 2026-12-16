// Highlighting of ink in the code blocks of the documentation

const name = "[A-Za-z_][\\w.]*";

export default {
	name: "ink",
	scopeName: "source.ink",
	patterns: [
		{ include: "#comments" },
		{
			match: `^\\s*(={2,})\\s*(function\\b)?\\s*(${name})?`,
			captures: {
				1: { name: "keyword.control.ink" },
				2: { name: "keyword.control.ink" },
				3: { name: "entity.name.function.ink" },
			},
		},
		{
			match: `^\\s*(=)\\s*(${name})`,
			captures: {
				1: { name: "keyword.control.ink" },
				2: { name: "entity.name.function.ink" },
			},
		},
		{
			match: `^\\s*(VAR|CONST|LIST|EXTERNAL)\\b\\s*(${name})`,
			captures: { 1: { name: "keyword.other.ink" }, 2: { name: "variable.other.ink" } },
		},
		{
			match: "^\\s*(INCLUDE)\\b\\s*(.*)$",
			captures: { 1: { name: "keyword.other.ink" }, 2: { name: "string.unquoted.ink" } },
		},
		{ match: "^\\s*TODO:.*$", name: "comment.line.ink" },
		{ match: "^\\s*((?:[*+]\\s*)+|(?:-(?!>)\\s*)+)", name: "keyword.operator.ink" },
		{
			begin: "^\\s*(~)",
			beginCaptures: { 1: { name: "keyword.operator.ink" } },
			end: "$",
			patterns: [{ include: "#logic" }],
		},
		{ include: "#text" },
	],
	repository: {
		comments: {
			patterns: [
				{ begin: "/\\*", end: "\\*/", name: "comment.block.ink" },
				{ match: "//.*$", name: "comment.line.ink" },
			],
		},
		text: {
			patterns: [
				{ include: "#comments" },
				{ match: "\\\\.", name: "constant.character.escape.ink" },
				{ match: "#[^\\[\\]#{]*", name: "entity.name.tag.ink" },
				{ include: "#diverts" },
				{ match: "<>", name: "keyword.operator.ink" },
				{
					begin: "\\{",
					end: "\\}",
					beginCaptures: { 0: { name: "keyword.operator.ink" } },
					endCaptures: { 0: { name: "keyword.operator.ink" } },
					patterns: [{ include: "#text" }, { include: "#logic" }],
				},
			],
		},
		diverts: {
			match: `(<-|->->|->)\\s*(${name})?`,
			captures: { 1: { name: "keyword.control.ink" }, 2: { name: "entity.name.function.ink" } },
		},
		logic: {
			patterns: [
				{ include: "#comments" },
				{ include: "#diverts" },
				{ match: '"[^"]*"', name: "string.quoted.double.ink" },
				{ match: "\\b\\d+(?:\\.\\d+)?\\b", name: "constant.numeric.ink" },
				{ match: "\\b(?:true|false)\\b", name: "constant.language.ink" },
				{ match: "\\b(?:temp|return|ref|else|not|and|or|mod|has|hasnt)\\b", name: "keyword.control.ink" },
				{ match: `${name}(?=\\()`, name: "entity.name.function.ink" },
			],
		},
	},
};
