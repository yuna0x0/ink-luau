import { Server, ink as runtime, Stories } from "@yuna0x0/ink-roblox";
import { attach, attachGroup, detach, refresh } from "@yuna0x0/ink-roblox-debugger";
import ink from "@yuna0x0/ink-luau";

assert(ink.Compatibility.story(21) && !ink.Compatibility.story(22));
assert(ink.Compatibility.save(10) && !ink.Compatibility.save(11));

const [folder, conflict] = Stories.root();
assert(folder === undefined && conflict === undefined);
const fixtures = game.GetService("ServerStorage").WaitForChild("stories") as ModuleScript;
const stories = require(fixtures) as Record<string, string>;

const compiler = new ink.Compiler("INCLUDE scene.ink\n-> scene", {
	sourceFilename: "main.ink",
	countAllVisits: true,
	fileHandler: {
		ResolveInkFilename(name) {
			return "dir/" + name;
		},
		LoadInkFileContents(filename) {
			assert(filename === "dir/scene.ink");
			return "== scene\nVisit {scene}\n-> END";
		},
	},
});
const compiled = compiler.Compile();
assert(compiled !== undefined && compiled.Continue() === "Visit 1\n");
assert(new ink.Story(compiled.ToJson()).Continue() === "Visit 1\n");
const diagnostics = new Array<string>();
const invalid = ink.Compiler.new("-> missing", {
	errorHandler: (message, severity) => diagnostics.push(`${severity} ${message}`),
});
assert(invalid.Compile() === undefined && diagnostics.size() === 1);
assert(diagnostics[0].find("Error ERROR", 1, true)[0] === 1);

const story = new ink.Story(stories.observer);
story.onError = (message, kind) => error(`${kind}: ${message}`);
const changes = new Array<number>();
const observe: ink.VariableObserver = (name, value) => {
	assert(name === "testVar" && typeIs(value, "number"));
	changes.push(value);
};
story.ObserveVariable("testVar", observe);
story.ContinueMaximally();
assert(changes[0] === 15);
story.RemoveVariableObserver(observe);

const first: ink.Choice = story.currentChoices[0];
assert(first.index === 1 && first.text === "choice");
const save = story.state.ToJson();
const events = new Array<string>();
story.onMakeChoice = (choice) => {
	events.push(choice.text);
};
story.state.onDidLoadState = () => {
	events.push("loaded");
};
story.ChooseChoiceIndex(first.index);
story.ContinueMaximally();
assert(story.variablesState.testVar === 25 && changes.size() === 1);
story.state.LoadJson(save);
assert(story.currentChoices[0].text === first.text);
assert(events.join(",") === "choice,loaded");

const functions = ink.Story.new(stories.functions);
const [sum, text] = functions.EvaluateFunction("add", ink.int(1.9), 2);
assert(sum === 3 && text === "x = 1, y = 2\n");
const [half] = functions.EvaluateFunction("half", ink.float(3));
assert(half === 1.5);

const external = new ink.Story(stories.external);
external.BindExternalFunction("message", (text: string) => {
	assert(text === "hello world");
});
external.BindExternalFunction("multiply", (x: number, y: number) => x * y);
external.BindExternalFunction("times", (count: number, text: string) => text.rep(count));
assert(external.Continue() === "15\n");
assert(external.Continue() === "knock knock knock\n");

const lists = new ink.Story(stories.lists);
assert(lists.mainContentContainer.kind === "Container");
assert(lists.listDefinitions.findSingleItemList("blue")?.value.Count === 1);
const colours = new ink.InkList("Colour", lists);
colours.AddItem("blue");
assert(colours.Equals(ink.InkList.FromString("blue", lists)));
lists.variablesState.chosen = colours;
const chosen = lists.variablesState.chosen;
assert(ink.InkList.is(chosen) && chosen.maxItem?.value === 5);
assert(lists.Continue() === "blue\n");

const dialogue = new ink.Compiler("VAR reply = \"Hello!\"\n{reply}\n-> END").Compile();
assert(dialogue !== undefined && runtime === ink);
const json = dialogue.ToJson();
const group = Server.group({ stories: { Quest: { story: json }, Shop: { story: json, saveVersion: 2 } } });
const server = group.Quest;
assert(group.Shop !== group.Quest && attachGroup(group, "Off"));
detach();
assert(!server.UsesStore() && Stories.list().size() === 0);
const unsubscribe = server.ObserveStory((player, turnId) => {
	if (turnId !== undefined) print(player.Name, turnId);
});
unsubscribe();
assert(attach(server, "View"));
for (const player of game.GetService("Players").GetPlayers()) refresh(player);
detach();
assert(attach(server, "View"));
script.SetAttribute("PackagesPassed", true);
print("ink roblox-ts tests passed");
