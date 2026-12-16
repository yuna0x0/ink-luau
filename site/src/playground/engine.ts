// Talks to the worker that runs the stories.

export interface Problem {
	line: number;
	message: string;
	severity: 'Error' | 'Warning' | 'Author';
}

export interface Step {
	/** Starts at 1 */
	index: number;
	text: string;
}

export interface Request {
	source: string;
	steps: Step[];
	seed: number;
}

export interface Result {
	compiled: boolean;
	diagnostics: Problem[];
	turns: { lines: { text: string; tags: string[] }[]; choice?: string }[];
	choices: { text: string; tags: string[] }[];
	variables: { name: string; value: string }[];
	warnings: string[];
	failure?: string;
}

const START_SECONDS = 60;
const RUN_SECONDS = 5;

export class Engine {
	private worker?: Worker;
	private started = false;
	private last = 0;
	private cancel?: () => void;

	constructor(private address: string) {}

	/** Resolves to nothing if another run starts before this one is done. */
	run(request: Request): Promise<Result | undefined> {
		this.cancel?.();
		return new Promise((resolve, reject) => {
			const worker = (this.worker ??= new Worker(this.address));
			const id = ++this.last;
			const finish = () => {
				clearTimeout(timer);
				worker.removeEventListener('message', onMessage);
				worker.removeEventListener('error', onError);
				this.cancel = undefined;
			};
			const fail = (message: string) => {
				finish();
				this.stop();
				reject(new Error(message));
			};
			const onMessage = ({ data }: MessageEvent) => {
				if (data.id !== id) return;
				this.started = true;
				finish();
				if (data.error) reject(new Error(data.error));
				else resolve(data.result);
			};
			const onError = () => fail('The playground could not be loaded.');
			// A story can run forever.
			const timer = setTimeout(
				() => fail('The story did not stop. Does it have an endless loop?'),
				(this.started ? RUN_SECONDS : START_SECONDS) * 1000,
			);
			this.cancel = () => {
				finish();
				resolve(undefined);
			};
			worker.addEventListener('message', onMessage);
			worker.addEventListener('error', onError);
			worker.postMessage({ id, ...request });
		});
	}

	stop() {
		this.worker?.terminate();
		this.worker = undefined;
		this.started = false;
	}
}
