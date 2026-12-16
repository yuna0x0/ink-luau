// Runs the ink library in Luau's web build. Every run starts in a new Luau
// state, so a request holds the source and all choices made so far.

self.createInkEngine = () => {
	const encoder = new TextEncoder();
	const decoder = new TextDecoder();
	let compiled;

	const quote = (text) =>
		`"${text.replace(/[\\"\x00-\x1f\x7f]/g, (c) => `\\${String(c.charCodeAt(0)).padStart(3, "0")}`)}"`;

	const start = (room) =>
		new Promise((resolve, reject) => {
			const lines = [];
			let memory;
			const Module = {
				print: (line) => lines.push(line),
				printErr: (line) => lines.push(line),
				instantiateWasm(imports, done) {
					compiled ??= WebAssembly.compile(Module.binary());
					compiled
						.then((module) => WebAssembly.instantiate(module, imports))
						.then((instance) => {
							memory = Object.values(instance.exports).find(
								(value) => value instanceof WebAssembly.Memory,
							);
							done(instance);
						})
						.catch(reject);
					return {};
				},
				onRuntimeInitialized() {
					resolve((source) => {
						// The build passes text on its stack, which is too small for the
						// library. Nothing uses the end of the memory yet, and Luau copies
						// the text before it does anything else.
						const bytes = new Uint8Array(memory.buffer);
						const at = bytes.length - room;
						bytes.set(source, at);
						bytes[at + source.length] = 0;
						const error = Module._executeScript(at);
						if (error) {
							const now = new Uint8Array(memory.buffer);
							throw new Error(decoder.decode(now.slice(error, now.indexOf(0, error))));
						}
						return lines.at(-1);
					});
				},
			};
			self.createLuau(Module);
		});

	return async ({ source, steps, seed }) => {
		const list = steps.map(({ index, text }) => `{ index = ${index}, text = ${quote(text)} }`);
		const request = `local request = { seed = ${seed}, source = ${quote(source)}, steps = { ${list.join(", ")} } }\n`;
		const script = encoder.encode(self.inkLibrary + request + self.inkDriver);
		const run = await start(script.length + 1);
		return JSON.parse(run(script));
	};
};
