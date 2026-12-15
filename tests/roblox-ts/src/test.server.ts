import ink from "@yuna0x0/ink-luau";

const fixtures = game.GetService("ServerStorage").WaitForChild("stories") as ModuleScript;
const stories = require(fixtures) as Record<string, string>;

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

print("ink roblox-ts tests passed");
