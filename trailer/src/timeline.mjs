// When things happen, in seconds. The scenes, the clips and the sound use it.

// 120 beats per minute, so a beat is half a second and bars start at 1, 3, 5...
export const length = 40;

export const start = {
	hook: 0,
	game: 3,
	title: 10,
	editor: 13,
	play: 21,
	items: 24,
	list: 32,
	end: 35,
};

// Cuts from the recordings. `from` is a time in the take, and `speed` a factor.
const DESKTOP = "2896:1628:448:275";
const PHONE = "576:1200:852:421";
const EDITOR = "3740:1602:50:304";
const game = (at, length, take, from, phoneFrom) => ({
	at,
	length,
	wide: { take, from, crop: DESKTOP },
	tall: { take: "phone", from: phoneFrom, crop: PHONE },
	loud: true,
});
const editor = (at, length, from, speed) => {
	const cut = { take: "editor-far", from, speed, crop: EDITOR };
	return { at, length, wide: cut, tall: cut };
};

export const clips = {
	hello: game(3, 4, "captain", 2.6, 3.05),
	bay: game(7, 3, "captain", 10.65, 9.75),
	write: editor(13, 8, 3.91, 1.7),
	// The same typing in an editor that is drawn 1.5 times as large
	near: { at: 13, length: 8, wide: { take: "editor-near", from: 4.382, speed: 1.7, crop: EDITOR } },
	play: editor(21, 3, 19.95, 0.5),
	clerk: game(24, 2.5, "clerk", 2.75, 28.65),
	ticket: game(26.5, 2.5, "clerk", 11.3, 35.4),
	cheer: game(29, 3, "clerk", 42.4, 45.05),
};

// The editor in the film has 2 units for each point of its layout, which is
// 940 by 403 points. The close-up shows the part from 48 points downwards, and
// a picture has the header above it.
export const windowSize = [1880, 806];
export const close = { width: 1253.3, height: 536.8, y: 96, header: 100 };

// The text of the first scene and when its characters appear
export const code = [
	[["Ahoy! The ferry leaves soon.", "text"], [" # speaker: Captain", "tag"]],
	[["* ", "choice"], ["[Where does the ferry go?]", "text"]],
	[["* ", "choice"], ["[May I come aboard?]", "text"]],
];
export const typing = { from: 0.35, to: 2.35 };

export const chips = [
	"Saved progress",
	"Translations",
	"Phone, PC and console",
	"Editor in 15 languages",
	"roblox-ts types",
	"Lune and the Luau CLI",
];
export const chipStep = 0.25;

// When the cat closes its eyes in the last scene, and when it meows
export const blinks = [36.5, 36.8, 38.6];
export const meow = 36.5;
