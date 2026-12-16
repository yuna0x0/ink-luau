// Voices and harmony shared by the full trailer and the Creator Store edit.
export const RATE = 48000;

// F, G, E minor, A minor: one chord for each bar of two seconds
export const chords = [
	{ root: 41, notes: [65, 69, 72] },
	{ root: 43, notes: [67, 71, 74] },
	{ root: 40, notes: [64, 67, 71] },
	{ root: 45, notes: [64, 69, 72] },
];
export const end = { root: 36, notes: [64, 67, 72] };
export const PATTERN = [0, 2, 1, 2, 0, 2, 1, 2];

export function instruments(length) {
	const samples = Math.round(length * RATE);
	const track = () => [new Float32Array(samples), new Float32Array(samples)];

	// The same noise in each run
	let seed = 1;
	const random = () => {
		seed = (seed * 16807) % 2147483647;
		return seed / 2147483647;
	};
	const noise = () => random() * 2 - 1;
	const pitch = (note) => 440 * 2 ** ((note - 69) / 12);

	function add(target, at, seconds, pan, voice) {
		const first = Math.round(at * RATE);
		const left = Math.cos(((pan + 1) * Math.PI) / 4);
		const right = Math.sin(((pan + 1) * Math.PI) / 4);
		for (let i = 0; i < seconds * RATE; i++) {
			const index = first + i;
			if (index < 0 || index >= samples) continue;
			const value = voice(i / RATE, i);
			target[0][index] += value * left;
			target[1][index] += value * right;
		}
	}

	const saw = (phase) => 2 * (phase - Math.floor(phase + 0.5));
	const triangle = (phase) => 2 * Math.abs(saw(phase)) - 1;

	function lowpass() {
		let state = 0;
		return (value, cutoff) => {
			state += (1 - Math.exp((-2 * Math.PI * cutoff) / RATE)) * (value - state);
			return state;
		};
	}

	const music = track();
	const drums = track();
	const effects = track();

	const pluck = (at, note, volume, pan = 0) => {
		const frequency = pitch(note);
		const filter = lowpass();
		add(music, at, 0.7, pan, (t) => {
			const body = triangle(frequency * t) * 0.7 + saw(frequency * t * 1.003) * 0.3;
			return filter(body, 500 + 5000 * Math.exp(-t * 14)) * Math.exp(-t * 6) * Math.min(1, t * 400) * volume;
		});
	};
	const bass = (at, note, seconds, volume) => {
		const frequency = pitch(note);
		const filter = lowpass();
		add(music, at, seconds, 0, (t) => {
			const body = Math.sin(2 * Math.PI * frequency * t) + 0.35 * saw(frequency * t);
			return filter(body, 600) * Math.min(1, t * 200, (seconds - t) * 60) * Math.exp(-t * 1.2) * volume;
		});
	};
	const pad = (at, notes, seconds, volume) => {
		notes.forEach((note, i) => {
			for (const detune of [0.997, 1.003]) {
				const frequency = pitch(note) * detune;
				const filter = lowpass();
				add(music, at, seconds + 0.4, (i - 1) * 0.4, (t) =>
					filter(saw(frequency * t + i * 0.3), 900) * Math.min(1, t * 5, (seconds + 0.4 - t) * 2.5) * volume,
				);
			}
		});
	};
	const kick = (at, volume = 0.75) =>
		add(drums, at, 0.3, 0, (t) => Math.sin(2 * Math.PI * (48 * t + 5.5 * (1 - Math.exp(-t * 32)))) * Math.exp(-t * 11) * volume);
	const clap = (at, volume = 0.3) => {
		const low = lowpass();
		add(drums, at, 0.25, 0.1, (t) => {
			const value = noise();
			const burst = t < 0.025 ? Math.exp(-((t % 0.0085) * 260)) : Math.exp(-(t - 0.025) * 22);
			return (value - low(value, 1200)) * burst * volume;
		});
	};
	const hat = (at, volume = 0.1) => {
		const low = lowpass();
		add(drums, at, 0.06, -0.2, (t) => {
			const value = noise();
			return (value - low(value, 7000)) * Math.exp(-t * 70) * volume;
		});
	};

	// Effects
	const key = (at) => {
		const low = lowpass();
		const tone = 1500 + random() * 700;
		add(effects, at, 0.04, noise() * 0.3, (t) => (low(noise(), 3500) + Math.sin(2 * Math.PI * tone * t) * 0.25) * Math.exp(-t * 160) * 0.35);
	};
	const pop = (at, note) =>
		add(effects, at, 0.16, noise() * 0.4, (t) => Math.sin(2 * Math.PI * pitch(note) * (t + 0.006 * (1 - Math.exp(-t * 60)))) * Math.exp(-t * 26) * 0.3);
	const sweep = (at, seconds, volume = 0.22) => {
		const a = lowpass();
		const b = lowpass();
		add(effects, at, seconds, 0, (t) => {
			const x = t / seconds;
			const value = noise();
			const cutoff = 300 + 5000 * x * x;
			return (a(value, cutoff) - b(value, cutoff * 0.35)) * Math.sin(Math.PI * Math.min(1, x * 1.02)) ** 2 * volume * 3;
		});
	};

	return { samples, track, music, drums, effects, add, pluck, bass, pad, kick, clap, hat, key, pop, sweep, random };
}
