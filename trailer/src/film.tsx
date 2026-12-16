import { Img, Layout, Node, Rect, Txt, Video, type View2D } from "@motion-canvas/2d";
import {
	all,
	chain,
	createRef,
	createSignal,
	easeInCubic,
	easeInOutCubic,
	easeOutBack,
	easeOutCubic,
	linear,
	loop,
	range,
	spawn,
	type ThreadGenerator,
	useTime,
	waitFor,
} from "@motion-canvas/core";

import logo from "../../assets/branding/ink-luau-full-logo-dark.svg";
import cat from "../../site/src/assets/blob-cat.svg";
import blink from "../clips/blob-cat-blink.svg";
import { blinks, chipStep, chips, clips, close, code, length, start, typing, windowSize } from "./timeline.mjs";

type Clip = keyof typeof clips;
// The close-up of the editor is only in the wide film.
type Files = Record<Exclude<Clip, "near">, string> & { near?: string; header?: string };

const INTER = "Inter Variable";
const MONO = "JetBrains Mono Variable";
// The colours of the logo and the cat, and of the editor for the text
const DARK = "#1A1A1A";
const INK = "#333333";
const LIGHT = "#F2F2F2";
const YELLOW = "#FCC21B";
const CODE: Record<string, string> = { text: "#E6E6E6", tag: "#A5A0E8", choice: "#E2B35C" };
// The logo is turned by this angle.
const TILT = 14.568;

function* until(time: number): ThreadGenerator {
	const rest = time - useTime();
	if (rest > 0) yield* waitFor(rest);
}

export function* film(view: View2D, format: "wide" | "tall", files: Files): ThreadGenerator {
	const wide = format === "wide";
	const clock = createSignal(0);
	spawn(clock(length, length, linear));
	const stage = createRef<Node>();
	const captions = createRef<Node>();
	const front = createRef<Node>();
	view.add(
		<>
			<Rect size="100%" fill={DARK} />
			<Node ref={stage} />
			<Node ref={captions} />
			<Node ref={front} />
		</>,
	);

	// A label that pops up, and leaves when the next one comes
	let caption: Rect | undefined;
	function* say(text: string | null, color = YELLOW): ThreadGenerator {
		caption?.remove();
		caption = undefined;
		if (text === null) return;
		const label = createRef<Rect>();
		captions().add(
			<Rect
				ref={label}
				layout
				padding={wide ? [20, 42] : [24, 44]}
				radius={18}
				fill={color}
				y={wide ? -440 : -745}
				rotation={-2}
				scale={0}
				shadowColor="#00000066"
				shadowBlur={30}
				shadowOffsetY={8}
			>
				<Txt
					text={text}
					fontFamily={INTER}
					fontWeight={800}
					fontSize={wide ? 58 : 62}
					fill={color === YELLOW ? DARK : LIGHT}
					textAlign="center"
				/>
			</Rect>,
		);
		caption = label();
		yield* label().scale(1, 0.35, easeOutBack);
	}

	// A turned square, like the one of the logo, that grows over the picture
	function* cover(at: number, color: string): ThreadGenerator {
		const square = createRef<Rect>();
		yield* until(at - 0.3);
		front().add(<Rect ref={square} size={0} radius={40} fill={color} rotation={TILT - 60} />);
		yield* all(square().size(2700, 0.3, easeInCubic), square().rotation(TILT, 0.3, easeOutCubic));
		square().remove();
	}

	// Plays the clip in the given video for its time.
	function* play(video: Video, name: Clip): ThreadGenerator {
		video.play();
		yield* waitFor(clips[name].length);
		video.pause();
	}

	yield* all(
		hook(),
		game(),
		title(),
		editor(),
		items(),
		list(),
		ending(),
		cover(start.title, INK),
		cover(start.list, YELLOW),
		cover(start.end, DARK),
	);
	yield* until(length);

	function* hook(): ThreadGenerator {
		const scene = createRef<Node>();
		const count = createSignal(0);
		// The tag does not fit into the upright picture at a readable size.
		const shown = wide ? code : code.map((line) => line.filter(([, kind]) => kind !== "tag"));
		const total = shown.flat().reduce((sum, [text]) => sum + text.length, 0);
		const size = wide ? 50 : 52;
		let before = 0;
		const lines = shown.map((line) => (
			<Layout height={size * 1.75} alignItems="center">
				{line.map(([text, kind]) => {
					const first = before;
					before += text.length;
					return (
						<Txt
							// Spaces at the end would be cut off.
							text={() => text.slice(0, Math.max(0, Math.round(count()) - first)).replace(/ /g, "\u00a0")}
							fontFamily={MONO}
							fontWeight={500}
							fontSize={size}
							fill={CODE[kind]}
						/>
					);
				})}
			</Layout>
		));
		stage().add(
			<Node ref={scene}>
				<Rect
					layout
					direction="column"
					width={wide ? 1590 : 1000}
					height={wide ? 400 : 420}
					y={wide ? 40 : -60}
					padding={wide ? 64 : 46}
					radius={24}
					fill="#222428"
					stroke="#3A3D42"
					lineWidth={2}
					justifyContent="center"
				>
					{lines}
				</Rect>
			</Node>,
		);
		spawn(say("Write this."));
		scene().scale(0.94);
		spawn(scene().scale(1, start.game - 0.25, easeOutCubic));
		yield* until(typing.from);
		yield* count(total, typing.to - typing.from, linear);
		yield* until(start.game - 0.22);
		yield* all(scene().scale(2.6, 0.22, easeInCubic), scene().opacity(0, 0.22, easeInCubic));
		scene().remove();
	}

	// Shows clips of the game one after the other. The wide picture is filled,
	// the upright one has a phone.
	function* show(names: Clip[], texts: string[]): ThreadGenerator {
		const scene = createRef<Node>();
		const holder = createRef<Rect>();
		yield* until(clips[names[0]].at);
		stage().add(
			<Node ref={scene}>
				{!wide && <Rect size={["100%", "100%"]} fill={YELLOW} />}
				{!wide && squares("#F2B200")}
				<Rect
					ref={holder}
					clip
					width={wide ? 1932 : 648}
					height={wide ? 1080 : 1350}
					y={wide ? 0 : 60}
					radius={wide ? 0 : 108}
					fill="#000000"
				/>
			</Node>,
		);
		for (const [i, name] of names.entries()) {
			yield* until(clips[name].at);
			const video = createRef<Video>();
			holder().add(<Video ref={video} src={files[name]} width={wide ? 1932 : 648} />);
			// Waits until the browser has the video.
			yield video();
			spawn(say(texts[i]));
			if (wide) {
				// A small push at each cut
				holder().scale(1.05);
				spawn(holder().scale(1, 0.5, easeOutCubic));
			} else if (i === 0) {
				holder().y(1500);
				spawn(holder().y(60, 0.45, easeOutBack));
			} else {
				holder().scale(1.05);
				spawn(holder().scale(1, 0.4, easeOutBack));
			}
			yield* play(video(), name);
		}
		scene().remove();
	}

	function* game(): ThreadGenerator {
		yield* show(["hello", "bay"], ["Get this.", "Choices change the story."]);
		spawn(say(null));
	}

	function* items(): ThreadGenerator {
		yield* show(["clerk", "ticket", "cheer"], ["Use your game's coins.", "Hand out items.", "Play animations."]);
		spawn(say(null));
	}

	// Large turned squares that move slowly, for an empty background
	function squares(color: string) {
		const width = wide ? 1920 : 1080;
		const height = wide ? 1080 : 1920;
		return (
			<Node>
				{range(7).map((i) => {
					const side = 150 + ((i * 97) % 190);
					const x = ((i * 463) % width) - width / 2;
					const y = ((i * 719) % height) - height / 2;
					return (
						<Rect size={side} radius={side * 0.05} fill={color} rotation={TILT} x={x} y={() => y - ((clock() * 14) % 400) + 120} />
					);
				})}
			</Node>
		);
	}

	function* title(): ThreadGenerator {
		const scene = createRef<Node>();
		const image = createRef<Img>();
		const text = createRef<Txt>();
		yield* until(start.title);
		stage().add(
			<Node ref={scene}>
				<Rect size={["100%", "100%"]} fill={INK} />
				{squares("#393939")}
				<Img ref={image} src={logo} width={wide ? 1280 : 960} y={wide ? -40 : -60} scale={0.5} opacity={0} />
				<Txt
					ref={text}
					text={wide ? "Branching dialogue for Roblox" : "Branching dialogue\nfor Roblox"}
					textAlign="center"
					fontFamily={INTER}
					fontWeight={700}
					fontSize={wide ? 60 : 72}
					lineHeight={wide ? 70 : 90}
					fill={YELLOW}
					y={wide ? 330 : 280}
					opacity={0}
				/>
			</Node>,
		);
		yield* all(image().scale(1, 0.5, easeOutBack), image().opacity(1, 0.2));
		yield* all(text().opacity(1, 0.25), text().y(text().y() - 24, 0.35, easeOutCubic));
		yield* until(start.editor - 0.25);
		yield* all(scene().scale(1.5, 0.25, easeInCubic), scene().opacity(0, 0.25, easeInCubic));
		scene().remove();
	}

	function* editor(): ThreadGenerator {
		const scene = createRef<Node>();
		yield* until(start.editor);
		stage().add(<Node ref={scene} />);
		spawn(
			(function* () {
				yield* say("Write in Roblox Studio.");
				yield* until(17);
				yield* say("Suggestions as you type.");
				yield* until(start.play);
				yield* say("Play it right there.");
			})(),
		);

		// The window, with a point of it in the middle of its parent
		const [width, height] = windowSize;
		const place = (x: number, y: number, scale: number): [number, number] => [
			(width / 2 - x) * scale,
			(height / 2 - y) * scale,
		];
		const look = (target: Node, x: number, y: number, scale: number, time: number) =>
			all(target.scale(scale, time, easeInOutCubic), target.position(place(x, y, scale), time, easeInOutCubic));

		const first: Video[] = [];
		const second: Video[] = [];
		const closeup = createRef<Node>();
		const near = createRef<Video>();
		const add = (parent: Node, x: number, y: number, scale: number) => {
			const body = createRef<Rect>();
			const write = createRef<Video>();
			const run = createRef<Video>();
			parent.add(
				<Rect ref={body} width={width} height={height} radius={18} clip scale={scale} position={place(x, y, scale)}>
					<Video ref={write} src={files.write} width={width} />
					<Video ref={run} src={files.play} width={width} opacity={0} />
				</Rect>,
			);
			first.push(write());
			second.push(run());
			return body();
		};

		if (wide) {
			const left = close.width / 2 - width / 2;
			const parent = createRef<Node>();
			scene().add(
				<>
					{squares("#202020")}
					<Node ref={parent} />
				</>,
			);
			// At this scale a pixel of the close-up is a pixel of the film.
			const body = add(parent(), 610, 252, 1.492);
			body.add(
				<Node ref={closeup}>
					<Video ref={near} src={files.near} width={close.width} x={left} y={close.y + close.height / 2 - height / 2} />
					<Img src={files.header} width={close.width} x={left} y={close.header / 2 - height / 2} />
				</Node>,
			);
			spawn(
				(function* () {
					yield* until(16.6);
					yield* look(body, 600, 330, 1.6, 0.6);
					yield* until(18.4);
					yield* all(look(body, 940, 365, 0.97, 0.9), closeup().opacity(0, 0.9, easeInCubic));
				})(),
			);
		} else {
			const top = createRef<Rect>();
			const bottom = createRef<Rect>();
			scene().add(
				<>
					{squares("#202020")}
					<Rect ref={top} clip width={1010} height={880} y={-195} radius={28} fill="#222428" stroke="#3A3D42" lineWidth={3} />
					<Rect ref={bottom} clip width={1010} height={560} y={1300} radius={28} fill="#1B1B1F" stroke="#3A3D42" lineWidth={3} />
				</>,
			);
			const body = add(top(), 452, 413, 1.12);
			add(bottom(), 1488, 316, 1.24);
			spawn(
				(function* () {
					yield* until(18.4);
					yield* all(
						top().height(640, 0.7, easeInOutCubic),
						top().y(-330, 0.7, easeInOutCubic),
						bottom().y(310, 0.7, easeInOutCubic),
						look(body, 452, 394, 1.12, 0.7),
					);
				})(),
			);
		}
		const writing = wide ? [...first, near()] : first;
		for (const video of [...writing, ...second]) yield video;
		scene().opacity(0);
		spawn(scene().opacity(1, 0.2));
		yield* all(...writing.map((video) => play(video, "write")));
		for (const video of second) video.opacity(1);
		for (const video of first) video.opacity(0);
		yield* all(...second.map((video) => play(video, "play")));
		scene().remove();
	}

	function* list(): ThreadGenerator {
		const scene = createRef<Node>();
		yield* until(start.list);
		stage().add(
			<Node ref={scene}>
				<Rect size={["100%", "100%"]} fill={YELLOW} />
				{squares("#F2B200")}
			</Node>,
		);
		spawn(say("Also included:", INK));
		yield* until(start.list + 0.3);
		for (const [i, text] of chips.entries()) {
			const chip = createRef<Rect>();
			const x = wide ? (i % 2 ? 440 : -440) : 0;
			const y = wide ? -190 + Math.floor(i / 2) * 200 : -480 + i * 165;
			scene().add(
				<Rect ref={chip} width={wide ? 820 : 880} height={wide ? 150 : 130} radius={24} fill={DARK} x={x} y={y} scale={0}>
					<Txt text={text} fontFamily={INTER} fontWeight={700} fontSize={wide ? 54 : 58} fill={LIGHT} />
				</Rect>,
			);
			spawn(chip().scale(1, 0.35, easeOutBack));
			yield* waitFor(chipStep);
		}
		yield* until(start.end);
		scene().remove();
		spawn(say(null));
	}

	function* ending(): ThreadGenerator {
		const scene = createRef<Node>();
		const body = createRef<Node>();
		const eyes = createRef<Img>();
		const words = createRef<Node>();
		yield* until(start.end);
		const width = wide ? 620 : 720;
		const height = width * 0.9;
		const floor = wide ? 360 : 60;
		stage().add(
			<Node ref={scene}>
				<Rect size={["100%", "100%"]} fill={DARK} />
				{squares("#202020")}
				{/* The cat stands on this point, so it can be squeezed. */}
				<Node ref={body} x={wide ? -500 : 0} y={1300}>
					<Img src={cat} width={width} y={-height / 2} />
					<Img ref={eyes} src={blink} width={width} y={-height / 2} opacity={0} />
				</Node>
				<Node ref={words} x={wide ? 370 : 0} y={wide ? 0 : 250} opacity={0}>
					<Txt text="ink-luau" fontFamily={INTER} fontWeight={800} fontSize={wide ? 190 : 180} fill={LIGHT} y={wide ? -130 : 0} />
					<Rect layout padding={[18, 34]} radius={16} fill={YELLOW} y={wide ? 40 : 170}>
						<Txt text="ink-luau.yuna0x0.com" fontFamily={MONO} fontWeight={700} fontSize={wide ? 54 : 58} fill={DARK} />
					</Rect>
					<Txt
						text={"Free and open source.\nA community-made port of ink by inkle."}
						textAlign="center"
						fontFamily={INTER}
						fontWeight={500}
						fontSize={wide ? 36 : 38}
						lineHeight={54}
						fill="#A6A6A6"
						y={wide ? 180 : 310}
					/>
				</Node>
			</Node>,
		);
		yield* body().y(floor, 0.38, easeOutCubic);
		spawn(all(words().opacity(1, 0.25), words().y(words().y() - 30, 0.4, easeOutCubic)));
		yield* body().scale([1.12, 0.86], 0.1, easeOutCubic);
		yield* body().scale([0.95, 1.06], 0.14, easeInOutCubic);
		yield* body().scale(1, 0.16, easeInOutCubic);
		spawn(
			loop(Infinity, () =>
				chain(body().scale([1.015, 0.985], 0.5, easeInOutCubic), body().scale([0.99, 1.012], 0.5, easeInOutCubic)),
			),
		);
		for (const time of blinks) {
			yield* until(time);
			eyes().opacity(1);
			yield* waitFor(0.12);
			eyes().opacity(0);
		}
		yield* until(length);
	}
}
