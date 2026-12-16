import { indentWithTab } from '@codemirror/commands';
import { HighlightStyle, syntaxHighlighting } from '@codemirror/language';
import { lintGutter, setDiagnostics, type Diagnostic } from '@codemirror/lint';
import { EditorState } from '@codemirror/state';
import { EditorView, keymap, lineNumbers } from '@codemirror/view';
import { tags } from '@lezer/highlight';
import { minimalSetup } from 'codemirror';

import { ink } from './ink-mode';
import type { Problem } from './engine';

const colors = HighlightStyle.define([
	{ tag: tags.keyword, color: 'var(--ink-keyword)' },
	{ tag: tags.variableName, color: 'var(--ink-name)' },
	{ tag: tags.string, color: 'var(--ink-string)' },
	{ tag: tags.number, color: 'var(--ink-number)' },
	{ tag: tags.comment, color: 'var(--ink-comment)' },
	{ tag: tags.meta, color: 'var(--ink-tag)' },
]);

const theme = EditorView.theme({
	'&': { color: 'var(--sl-color-white)', backgroundColor: 'transparent' },
	'&.cm-focused': { outline: '2px solid var(--sl-color-gray-3)', outlineOffset: '-2px' },
	'.cm-scroller': { fontFamily: 'var(--sl-font-mono)', fontSize: '0.8125rem', lineHeight: '1.6' },
	'.cm-content': {
		caretColor: 'var(--sl-color-white)',
		padding: '0.5rem 0',
		fontVariantLigatures: 'none',
	},
	'.cm-cursor': { borderLeftColor: 'var(--sl-color-white)' },
	'.cm-gutters': {
		backgroundColor: 'transparent',
		color: 'var(--sl-color-gray-3)',
		border: 'none',
	},
	'&.cm-focused > .cm-scroller > .cm-selectionLayer .cm-selectionBackground, .cm-selectionBackground':
		{ backgroundColor: 'color-mix(in srgb, var(--sl-color-gray-3) 35%, transparent)' },
	'.cm-tooltip': {
		backgroundColor: 'var(--sl-color-bg-nav)',
		color: 'var(--sl-color-white)',
		border: '1px solid var(--sl-color-gray-5)',
	},
});

export function createEditor(parent: HTMLElement, doc: string, onChange: (text: string) => void) {
	const view = new EditorView({
		parent,
		state: EditorState.create({
			doc,
			extensions: [
				minimalSetup,
				lineNumbers(),
				lintGutter(),
				ink,
				syntaxHighlighting(colors),
				theme,
				EditorView.lineWrapping,
				EditorState.tabSize.of(4),
				keymap.of([indentWithTab]),
				EditorView.contentAttributes.of({
					'aria-label': 'Ink source. Press Escape, then Tab, to leave the editor.',
				}),
				EditorView.updateListener.of((update) => {
					if (update.docChanged) onChange(update.state.doc.toString());
				}),
			],
		}),
	});
	const lineAt = (number: number) =>
		view.state.doc.line(Math.min(Math.max(number, 1), view.state.doc.lines));
	return {
		text: () => view.state.doc.toString(),
		replace(text: string) {
			view.dispatch({ changes: { from: 0, to: view.state.doc.length, insert: text } });
		},
		mark(problems: Problem[]) {
			const list = problems.map(({ line, message, severity }): Diagnostic => {
				const { from, to } = lineAt(line);
				return { from, to, message, severity: severity === 'Error' ? 'error' : 'warning' };
			});
			view.dispatch(setDiagnostics(view.state, list));
		},
		goTo(line: number) {
			view.dispatch({ selection: { anchor: lineAt(line).from }, scrollIntoView: true });
			view.focus();
		},
	};
}
