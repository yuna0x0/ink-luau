// Makes the sound of the trailer: music and effects from simple waves, the
// recorded sound of the game, and the recording of a cat. Writes output/wide.wav and output/tall.wav.
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { chips, chipStep, clips, code, length, meow, start, typing } from "../src/timeline.mjs";

const RATE = 48000;
const BEAT = 0.5;
const path = (name) => fileURLToPath(new URL(`../${name}`, import.meta.url));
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

// F, G, E minor, A minor: one chord for each bar of two seconds
const chords = [
	{ root: 41, notes: [65, 69, 72] },
	{ root: 43, notes: [67, 71, 74] },
	{ root: 40, notes: [64, 67, 71] },
	{ root: 45, notes: [64, 69, 72] },
];
const end = { root: 36, notes: [64, 67, 72] };
const PATTERN = [0, 2, 1, 2, 0, 2, 1, 2];

// Before the first bar: a few notes while the text appears
[60, 64, 67, 72, 76].forEach((note, i) => pluck(0.5 + i * BEAT, note, 0.32, (i % 2) - 0.5));
sweep(2.2, 0.8);

for (let bar = 0; 3 + bar * 2 < length; bar++) {
	const at = 3 + bar * 2;
	const last = at >= start.end;
	const chord = last ? end : chords[bar % 4];
	if (at > start.end + 1) break;
	// Quiet below the sound of the game
	const quiet = at < start.title - 1;
	const full = !quiet;
	pad(at, chord.notes, last ? 4 : 2, quiet ? 0.035 : 0.045);
	if (last) {
		bass(at, chord.root, 3.5, 0.5);
		kick(at, 0.9);
		[60, 64, 67, 72, 76, 79, 84].forEach((note, i) => pluck(at + i * 0.125, note, 0.4, (i % 3) * 0.5 - 0.5));
		[72, 76, 79, 84].forEach((note, i) => pluck(at + 2 + i * 0.25, note, 0.22, (i % 3) * 0.5 - 0.5));
		continue;
	}
	for (let step = 0; step < 8; step++) {
		const time = at + step * 0.25;
		const note = chord.notes[PATTERN[step]] + (step % 4 === 3 ? 12 : 0);
		pluck(time, note + (full ? 12 : 0), quiet ? 0.16 : 0.26, step % 2 ? 0.5 : -0.5);
		if (full) hat(time + 0.125, 0.07);
		hat(time, quiet ? 0.04 : 0.1);
	}
	for (const beat of quiet ? [0] : [0, 0.75, 1.25, 1.5]) bass(at + beat, chord.root, 0.45, quiet ? 0.3 : 0.42);
	kick(at, quiet ? 0.4 : 0.75);
	if (full) {
		kick(at + 0.75, 0.5);
		kick(at + 1.25, 0.6);
		clap(at + 0.5);
		clap(at + 1.5);
	}
}
// A short stop before the last scene
for (const channel of [...music, ...drums]) {
	for (let i = Math.round((start.end - 0.5) * RATE); i < start.end * RATE; i++) channel[i] *= 0.12;
}

const characters = code.flat().reduce((sum, [text]) => sum + text.length, 0);
for (let i = 0; i < characters; i += 2) key(typing.from + ((typing.to - typing.from) * i) / characters);
for (let t = start.editor + 0.1; t < start.play - 0.3; t += 0.075 + random() * 0.05) {
	// Pauses at the suggestion, as in the recording
	if (t < 17.2 || t > 17.65) key(t);
}
for (const at of [start.title, start.list, start.end]) sweep(at - 0.45, 0.6);
chips.forEach((_, i) => pop(start.list + 0.3 + i * chipStep, 72 + [0, 2, 4, 7, 9, 12][i]));
pop(start.end + 0.35, 79);
pop(start.end + 0.5, 84);

// The recording of a cat
const recording = readFileSync(path("clips/meow.f32"));
const voice = new Float32Array(recording.buffer, recording.byteOffset, recording.length >> 2);
const loudest = voice.reduce((most, value) => Math.max(most, Math.abs(value)), 0);
const cat = track();
add(cat, meow, voice.length / RATE, -0.1, (_, i) => ((voice[i] ?? 0) / loudest) * 0.8);

for (const format of ["wide", "tall"]) {
	// How much the music steps back for the game
	const duck = new Float32Array(samples).fill(1);
	const game = track();
	for (const [name, clip] of Object.entries(clips)) {
		if (!clip.loud) continue;
		const bytes = readFileSync(path(`clips/${format}/${name}.f32`));
		const source = new Float32Array(bytes.buffer, bytes.byteOffset, bytes.length >> 2);
		const first = Math.round(clip.at * RATE);
		const count = Math.round(clip.length * RATE);
		for (let i = 0; i < count && i * 2 + 1 < source.length; i++) {
			const fade = Math.min(1, i / 480, (count - i) / 2400);
			game[0][first + i] += source[i * 2] * fade;
			game[1][first + i] += source[i * 2 + 1] * fade;
			duck[first + i] = clip.at < start.title ? 0.75 : 0.6;
		}
	}
	duck.fill(0.5, Math.round((meow - 0.05) * RATE), Math.round(meow * RATE) + voice.length);
	let peak = 0;
	for (const channel of game) for (const value of channel) peak = Math.max(peak, Math.abs(value));
	const gain = 0.6 / peak;

	const output = Buffer.alloc(44 + samples * 4);
	output.write("RIFF", 0);
	output.writeUInt32LE(36 + samples * 4, 4);
	output.write("WAVEfmt ", 8);
	output.writeUInt32LE(16, 16);
	output.writeUInt16LE(1, 20);
	output.writeUInt16LE(2, 22);
	output.writeUInt32LE(RATE, 24);
	output.writeUInt32LE(RATE * 4, 28);
	output.writeUInt16LE(4, 32);
	output.writeUInt16LE(16, 34);
	output.write("data", 36);
	output.writeUInt32LE(samples * 4, 40);
	let smooth = 1;
	for (let i = 0; i < samples; i++) {
		smooth += (duck[i] - smooth) * 0.0006;
		const fade = Math.min(1, (samples - i) / (1.5 * RATE));
		for (let side = 0; side < 2; side++) {
			const mix = (music[side][i] * 0.8 + drums[side][i] * 0.7) * smooth + effects[side][i] + game[side][i] * gain;
			// The music fades out at the end, the cat does not
			output.writeInt16LE(Math.round(Math.tanh((mix * fade + cat[side][i]) * 1.1) * 0.95 * 32767), 44 + i * 4 + side * 2);
		}
	}
	mkdirSync(path("output"), { recursive: true });
	writeFileSync(path(`output/${format}.wav`), output);
	console.log(`output/${format}.wav, game raised by ${(20 * Math.log10(gain)).toFixed(1)} dB`);
}
