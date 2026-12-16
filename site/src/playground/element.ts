import { compressToEncodedURIComponent, decompressFromEncodedURIComponent } from 'lz-string';

import type { createEditor } from './editor';
import type english from '../content/i18n/en.json';
import { Engine, type Result, type Step } from './engine';

const ADDRESS_PREFIX = '#code/';
const TYPING_MILLISECONDS = 400;

type Texts = {
	[Key in keyof typeof english as Key extends `playground.${infer Name}` ? Name : never]: string;
};

const create = <K extends keyof HTMLElementTagNameMap>(
	name: K,
	className: string,
	text: string,
): HTMLElementTagNameMap[K] => {
	const element = document.createElement(name);
	element.className = className;
	element.textContent = text;
	return element;
};

class InkPlayground extends HTMLElement {
	private texts!: Texts;
	private engine!: Engine;
	private editor?: ReturnType<typeof createEditor>;
	private source = '';
	private steps: Step[] = [];
	private seed = 1;
	private result?: Result;
	private playing = false;
	private showVariables = false;
	private typing?: ReturnType<typeof setTimeout>;

	private find<T extends HTMLElement>(selector: string): T {
		return this.querySelector<T>(selector)!;
	}

	connectedCallback() {
		if (this.engine) return;
		this.texts = JSON.parse(this.dataset.texts!);
		this.engine = new Engine(this.dataset.engine!);
		this.source = this.find('.editor code').textContent ?? '';
		this.addEventListener('click', (event) => {
			const button = (event.target as Element).closest<HTMLElement>('[data-action]');
			if (button) this.act(button.dataset.action!);
		});
		const select = this.querySelector('select');
		select?.addEventListener('change', () => {
			history.replaceState(null, '', location.pathname + location.search);
			this.open(select.value);
		});
		if ('page' in this.dataset) {
			this.readAddress();
			addEventListener('hashchange', () => this.readAddress());
		}
		if ('autoplay' in this.dataset) {
			void this.start();
			return;
		}
		const observer = new IntersectionObserver((entries) => {
			if (entries.some((entry) => entry.isIntersecting)) {
				observer.disconnect();
				void this.load();
			}
		});
		observer.observe(this);
	}

	private async load() {
		if (this.editor) return;
		const { createEditor } = await import('./editor');
		if (this.editor) return;
		const parent = this.find('.editor');
		parent.replaceChildren();
		this.editor = createEditor(parent, this.source, this.texts.editor, (text) => {
			this.source = text;
			if (this.querySelector('select') && ![...this.find<HTMLSelectElement>('select').options].some((option) => option.value === text)) {
				this.find<HTMLSelectElement>('select').value = '';
			}
			clearTimeout(this.typing);
			if (this.playing) this.typing = setTimeout(() => void this.run(), TYPING_MILLISECONDS);
		});
	}

	private open(source: string) {
		this.source = source;
		this.steps = [];
		this.seed = this.newSeed();
		this.editor?.replace(source);
		clearTimeout(this.typing);
		if (this.playing) void this.run();
	}

	private readAddress() {
		if (!location.hash.startsWith(ADDRESS_PREFIX)) return;
		const source = decompressFromEncodedURIComponent(location.hash.slice(ADDRESS_PREFIX.length));
		if (!source || source === this.source) return;
		this.open(source);
		const select = this.find<HTMLSelectElement>('select');
		select.value = source;
		if (select.selectedIndex < 0) select.value = '';
	}

	private newSeed = () => Math.floor(Math.random() * 2 ** 31);

	private async start() {
		this.playing = true;
		this.find('[data-action="play"]').hidden = true;
		for (const name of ['back', 'restart', 'variables']) {
			this.find(`[data-action="${name}"]`).hidden = false;
		}
		this.find('.story').replaceChildren(create('p', 'hint', this.texts.loading));
		this.seed = this.newSeed();
		this.updateButtons();
		await this.load();
		await this.run();
	}

	private act(action: string) {
		if (action === 'play') {
			void this.start();
		} else if (action === 'restart') {
			this.steps = [];
			this.seed = this.newSeed();
			void this.run(true);
		} else if (action === 'back') {
			this.steps = this.steps.slice(0, -1);
			void this.run(true);
		} else if (action === 'variables') {
			this.showVariables = !this.showVariables;
			this.find('[data-action="variables"]').setAttribute('aria-pressed', String(this.showVariables));
			if (this.result) this.show(this.result);
		} else if (action === 'share') {
			void this.share();
		}
	}

	private async share() {
		const hash = ADDRESS_PREFIX + compressToEncodedURIComponent(this.source);
		history.replaceState(null, '', hash);
		const button = this.find('[data-action="share"]');
		try {
			await navigator.clipboard.writeText(location.href);
			button.textContent = this.texts.linkCopied;
		} catch {
			button.textContent = this.texts.linkInAddress;
		}
		setTimeout(() => (button.textContent = this.texts.copyLink), 2000);
	}

	private async run(fromPlayer = false) {
		const { source, steps, seed } = this;
		try {
			const result = await this.engine.run({ source, steps, seed });
			if (!result) return;
			this.editor?.mark(result.diagnostics);
			this.showProblems(result);
			// Keep the last story in view while the source has an error.
			if (result.compiled) {
				this.result = result;
				this.steps = steps.slice(0, result.turns.length - 1);
				this.show(result, fromPlayer);
			} else if (!this.result) {
				this.find('.story').replaceChildren(
					create('p', 'hint', this.texts.fixErrors),
				);
			}
		} catch (error) {
			const { message } = error as Error;
			const text = message === 'notLoaded' || message === 'endless' ? this.texts[message] : message;
			this.find('.story').replaceChildren(create('p', 'failure', text));
		}
		this.updateButtons();
	}

	private updateButtons() {
		this.find<HTMLButtonElement>('[data-action="back"]').disabled = this.steps.length === 0;
	}

	private showProblems({ diagnostics, warnings }: Result) {
		const list = this.find('.problems');
		const items = diagnostics.map(({ line, message, severity }) => {
			const item = document.createElement('li');
			const kind = { Author: 'TODO', Error: this.texts.error, Warning: this.texts.warning }[severity];
			const values: Record<string, string> = { line: String(line), kind, message };
			const text = this.texts.problem.replace(/\{(\w+)\}/g, (_, name) => values[name]);
			const button = create('button', severity === 'Error' ? '' : 'warning', text);
			button.type = 'button';
			button.addEventListener('click', () => this.editor?.goTo(line));
			item.append(button);
			return item;
		});
		items.push(...warnings.map((message) => create('li', 'warning', message)));
		list.replaceChildren(...items);
		list.hidden = items.length === 0;
	}

	private show(result: Result, fromPlayer = false) {
		const story = this.find('.story');
		if (this.showVariables) {
			this.showTable(story, result);
			return;
		}
		const content: HTMLElement[] = [];
		let newest: HTMLElement | undefined;
		result.turns.forEach(({ lines, choice }, turn) => {
			for (const { text, tags } of lines) {
				const line = create('p', '', text);
				line.append(...tags.map((tag) => create('span', 'tag', `# ${tag}`)));
				content.push(line);
				if (turn === result.turns.length - 1) newest ??= line;
			}
			if (choice !== undefined) content.push(create('p', 'made', choice));
		});
		result.choices.forEach(({ text, tags }, position) => {
			const button = create('button', 'choice', text || this.texts.noText);
			button.type = 'button';
			button.append(...tags.map((tag) => create('span', 'tag', `# ${tag}`)));
			button.addEventListener('click', () => {
				for (const other of story.querySelectorAll('button')) other.disabled = true;
				this.steps = [...this.steps, { index: position + 1, text }];
				void this.run(true);
			});
			content.push(button);
		});
		const failure = result.limited ? this.texts.limit : result.failure;
		if (failure) content.push(create('p', 'failure', failure));
		else if (result.choices.length === 0) content.push(create('p', 'end', this.texts.end));
		story.replaceChildren(...content);

		if (fromPlayer) {
			const top = newest ?? content.at(-1);
			story.scrollTop = top ? top.offsetTop - story.offsetTop - 16 : 0;
			const lines = result.turns.at(-1)?.lines.map(({ text }) => text) ?? [];
			this.find('.status').textContent = lines.join(' ');
			// The choice that had the focus is gone. Back and Restart keep it.
			if (this.find('.bar').contains(document.activeElement)) return;
			(story.querySelector<HTMLElement>('.choice') ?? story).focus({ preventScroll: true });
		}
	}

	private showTable(story: HTMLElement, { variables }: Result) {
		if (variables.length === 0) {
			story.replaceChildren(create('p', 'hint', this.texts.noVariables));
			return;
		}
		const table = document.createElement('table');
		for (const { name, value } of variables) {
			const row = table.insertRow();
			const head = create('th', '', name);
			head.scope = 'row';
			row.append(head);
			row.insertCell().textContent = value === '' ? this.texts.empty : value;
		}
		story.replaceChildren(table);
	}
}

customElements.define('ink-playground', InkPlayground);
