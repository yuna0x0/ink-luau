import { makeScene2D } from "@motion-canvas/2d";

import * as clips from "./clips-wide";
import { film } from "./film";

export default makeScene2D(function* (view) {
	yield* film(view, "wide", clips);
});
