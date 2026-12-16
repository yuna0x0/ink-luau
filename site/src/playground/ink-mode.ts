// Highlighting of ink in the editor of the playground

import { StreamLanguage, type StreamParser } from '@codemirror/language';

interface State {
	comment: boolean;
	/** Open braces, which can go on over several lines */
	depth: number;
	/** The rest of the line is code. */
	logic: boolean;
}

const NAME = /^[A-Za-z_][\w.]*/;

const parser: StreamParser<State> = {
	name: 'ink',
	startState: () => ({ comment: false, depth: 0, logic: false }),
	token(stream, state) {
		if (stream.sol()) state.logic = false;
		if (state.comment) {
			if (stream.skipTo('*/')) {
				stream.match('*/');
				state.comment = false;
			} else {
				stream.skipToEnd();
			}
			return 'comment';
		}
		if (stream.match('/*')) {
			state.comment = true;
			return 'comment';
		}
		if (stream.match(/^\/\/.*/)) return 'comment';

		if (stream.string.slice(0, stream.pos).trim() === '') {
			if (stream.eatSpace()) return null;
			if (stream.match(/^TODO:.*/)) return 'comment';
			if (stream.match(/^=+\s*(function\b)?\s*/)) {
				state.logic = true;
				return 'keyword';
			}
			if (stream.match(/^(VAR|CONST|LIST|EXTERNAL|INCLUDE)\b/) || stream.match('~')) {
				state.logic = true;
				return 'keyword';
			}
			if (stream.match(/^([*+]\s*)+/) || stream.match(/^(-(?!>)\s*)+/)) return 'keyword';
		}

		if (stream.match(/^(<-|->->|->)/)) {
			stream.match(/^\s*/);
			return 'keyword';
		}
		if (stream.match(/^\\./)) return 'string';
		if (stream.match('<>')) return 'keyword';
		if (stream.match('{')) {
			state.depth++;
			return 'keyword';
		}
		if (stream.match('}')) {
			state.depth = Math.max(0, state.depth - 1);
			return 'keyword';
		}
		if (!state.logic && stream.match(/^#[^\[\]#{]*/)) return 'meta';

		const before = stream.string.slice(0, stream.pos);
		if (/(<-|->)\s*$/.test(before) && stream.match(NAME)) return 'variableName';
		if (state.logic || state.depth > 0) {
			if (stream.match(/^"[^"]*"?/)) return 'string';
			if (stream.match(/^\d+(\.\d+)?/)) return 'number';
			if (stream.match(/^(true|false|temp|return|ref|else|not|and|or|mod|has|hasnt)\b/)) {
				return 'keyword';
			}
			if (stream.match(NAME)) return state.logic ? 'variableName' : null;
		}
		stream.next();
		stream.match(/^[^\\/<>{}#"\[\]\w-]+/);
		return null;
	},
	copyState: (state) => ({ ...state }),
	languageData: { commentTokens: { line: '//', block: { open: '/*', close: '*/' } } },
};

export const ink = StreamLanguage.define(parser);
