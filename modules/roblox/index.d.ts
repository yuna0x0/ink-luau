import type inkRuntime from "@yuna0x0/ink-luau";

/** The runtime used by the dialogue server. */
export const ink: typeof inkRuntime;
/** Text and tags delivered to the client. */
export interface Line { text: string; tags: string[] }
/** Use the supplied index when sending a choice. */
export interface Choice extends Line { index: number }
/** One delivery of lines and choices. */
export interface Turn { id: number; lines: Line[]; choices: Choice[] }
/** A Roblox data store or a compatible adapter. */
export type Store = Pick<GlobalDataStore, "UpdateAsync">;
/** Hooks for one story per player. */
export interface ServerOptions {
	story: string;
	setup?: (player: Player, story: inkRuntime.Story) => void;
	store?: Store;
	onReady?: (player: Player) => void;
	onTurn?: (player: Player, turn: Turn) => void;
	onEnd?: (player: Player) => void;
	onError?: (message: string, player: Player) => void;
}
/** Server-side conversation control. */
export interface Server {
	/** Check for a persistent story store. */
	UsesStore(): boolean;
	/** Observe loads, turns and conversation ends. Call the result to unsubscribe. */
	ObserveStory(callback: (player: Player, turnId: number | undefined) => void): () => void;
	/** Check whether the player's story is loaded and usable. */
	IsReady(player: Player): boolean;
	/** Check immediately before editing a variable. */
	CanEditVariables(player: Player): boolean;
	/** Read the current story for a player. */
	GetStory(player: Player): inkRuntime.Story | undefined;
	/** Resume the story or start at a path. */
	Start(player: Player, path?: string, ...args: unknown[]): boolean;
	/** Continue while the server-side check passes. */
	StartInteraction(player: Player, check: () => boolean, path?: string): boolean;
	/** End the conversation. */
	Stop(player: Player): void;
	/** Check whether the player is in dialogue. */
	IsTalking(player: Player): boolean;
	/** Request a save when a store is configured. */
	Save(player: Player): void;
}
/** A story in a group. Save versions default to 1. */
export type GroupStory = Omit<ServerOptions, "store"> & { saveVersion?: number };
/** Configure persistent IDs and a shared player store. */
export interface GroupOptions {
	stories: Readonly<Record<string, GroupStory>>;
	store?: Store;
	legacyStory?: string;
	onError?: (message: string, player: Player) => void;
}
/** One server handle per story ID. */
export type Group = Readonly<Record<string, Server>>;
/** Start once, using either the constructor or group. */
export const Server: {
	new (options: ServerOptions): Server;
	readonly new: (options: ServerOptions) => Server;
	/** Check the UTF-8 ID used in a group. */
	readonly validId: (id: string) => boolean;
	/** Stories share one foreground conversation and save record per player. */
	readonly group: <T extends GroupOptions>(options: T) => { readonly [K in keyof T["stories"]]: Server };
};
/** Handle incoming dialogue. */
export interface ClientOptions { onTurn: (turn: Turn) => void; onStop: () => void }
/** Player-side conversation control. */
export interface Client {
	/** Check a choice against the displayed turn. */
	CanChoose(index: number, turnId?: number): boolean;
	/** Submit a choice once. */
	Choose(index: number, turnId?: number): void;
	/** Stop listening. */
	Disconnect(): void;
}
/** Connect from a client script. */
export const Client: { new (options: ClientOptions): Client; readonly new: (options: ClientOptions) => Client };
/** Configure the supplied dialogue view. */
export interface ViewOptions {
	parent: Instance;
	onChoose: (index: number) => void;
	onClose?: () => void;
	onLine?: (line: Line) => void;
	onType?: (line: Line, character: string) => void;
	translate?: (line: Line) => string;
	translateSpeaker?: (speaker: string) => string;
}
/** Default dialogue UI. */
export interface DialogueView {
	/** Show a turn. */
	Show(turn: Turn): void;
	/** Check whether the view is visible. */
	IsOpen(): boolean;
	/** Check whether a line is appearing. */
	IsTyping(): boolean;
	/** Check whether choices are visible. */
	IsChoosing(): boolean;
	/** Advance a line. */
	Next(): void;
	/** Select a choice. */
	Choose(index: number): void;
	/** Close the view. */
	Hide(): void;
	/** Release the view and its connections. */
	Destroy(): void;
}
/** Create the player's view. */
export const DialogueView: { new (options: ViewOptions): DialogueView; readonly new: (options: ViewOptions) => DialogueView };
/** Bind an NPC and call the returned function to unbind. */
export const Interaction: {
	readonly bind: (server: Server, prompt: ProximityPrompt, knot: string | undefined, distance: number) => () => void;
};
/** Saved project metadata. */
export interface ProjectInfo { name: string; main: string; files: string[]; compileFailed: boolean }
/** Inspect saved projects on the server. */
export const Stories: {
	/** Resolve the project folder directly under ServerStorage. */
	readonly root: () => LuaTuple<[Folder | undefined, "conflict" | undefined]>;
	/** List saved projects. */
	readonly list: () => Folder[];
	/** Locate a project and optional source file. */
	readonly locate: (item?: Instance) => LuaTuple<[Folder | undefined, string | undefined]>;
	/** Read project metadata. */
	readonly inspect: (project: Instance) => ProjectInfo | undefined;
	/** Read the last successful build. */
	readonly read: (project: Instance) => string;
	/** Read the current build or return its error. */
	readonly tryRead: (project: Instance) => LuaTuple<[string | undefined, string | undefined]>;
};
/** Translate ink lines and choices. */
export const Localisation: {
	/** Resolve the player's translator. */
	readonly getTranslator: () => Translator;
	/** Translate an item with ink localisation tags. */
	readonly translate: (translator: Translator | undefined, item: Line) => string;
};
