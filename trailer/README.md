# Trailer

The [Motion Canvas](https://motioncanvas.io) project renders wide and vertical versions of the same film. Run the commands below in `trailer/` with Node.js, pnpm, ffmpeg and Chrome installed. To use another Chromium browser, set `CHROME` to its path.

## Local inputs

Supply these files before running `pnpm clips`. The recordings, extracted clips and rendered videos stay on your computer.

| File | Contents |
| --- | --- |
| `takes/captain.mov`, `takes/clerk.mov` | Desktop conversations with game audio |
| `takes/phone.mov` | Both conversations in portrait orientation with game audio |
| `takes/editor-far.mov`, `takes/editor-near.mov` | The same typing and preview sequence at two scales |
| `takes/editor-header.png` | Window capture at the closer scale |
| `sounds/cat-meow.mp3` | Short sound for the cat animation. See the [sound credit](../THIRD-PARTY-NOTICES.md#cat-meowing) |

Adjust the crop rectangles and start times in `src/timeline.mjs` for your recordings. The header crop is in `tools/clips.mjs`.

## Render

```sh
pnpm install
pnpm clips        # cuts the recordings in takes/
pnpm sound        # makes the music and adds the sound of the game
pnpm render wide  # writes output/ink-luau-trailer-wide.mp4
pnpm render tall  # writes output/ink-luau-trailer-tall.mp4
```

After preparing the clips, run `pnpm dev` to open the Motion Canvas editor. The scenes and text are in `src/film.tsx`.
