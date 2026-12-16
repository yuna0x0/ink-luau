importScripts("engine.js");

const run = self.createInkEngine();

self.onmessage = async ({ data }) => {
	try {
		self.postMessage({ id: data.id, result: await run(data) });
	} catch (error) {
		self.postMessage({ id: data.id, error: String(error?.message ?? error) });
	}
};
