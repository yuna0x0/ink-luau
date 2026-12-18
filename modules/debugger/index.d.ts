import type { Group, Server } from "@yuna0x0/ink-roblox";

/** Inspect one server in Studio. Rejects stored stories and live servers. */
export declare function attach(server: Server, panelMode?: "Off" | "View" | "Edit"): boolean;
/** Inspect a group without a store. Each player's panel follows their dialogue. */
export declare function attachGroup(group: Group, panelMode?: "Off" | "View" | "Edit"): boolean;
/** Refresh after changing variables between turns. */
export declare function refresh(player: Player): void;
/** Remove the inspector and its connections. */
export declare function detach(): void;
