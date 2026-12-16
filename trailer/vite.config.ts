import { createRequire } from "node:module";
import { defineConfig } from "vite";

// The plugin is a CommonJS package.
const require = createRequire(import.meta.url);
const motionCanvas = require("@motion-canvas/vite-plugin").default;

export default defineConfig({
	plugins: [motionCanvas({ project: ["./src/wide.ts", "./src/tall.ts"] })],
	server: { fs: { allow: [".."] } },
});
