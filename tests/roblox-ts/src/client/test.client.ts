import { Client, DialogueView } from "@yuna0x0/ink-roblox";

const view = new DialogueView({
	parent: game.GetService("Players").LocalPlayer.WaitForChild("PlayerGui"),
	onChoose: () => {},
});
const client = new Client({
	onTurn: turn => view.Show(turn),
	onStop: () => view.Hide(),
});
assert(!client.CanChoose(1) && !view.IsOpen());
client.Disconnect();
view.Destroy();
script.SetAttribute("PackagesPassed", true);
