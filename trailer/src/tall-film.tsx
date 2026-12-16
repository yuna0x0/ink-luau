import { makeScene2D } from "@motion-canvas/2d";

import * as clips from "./clips-tall";
import { film } from "./film";

export default makeScene2D(function* (view) {
	yield* film(view, "tall", clips);
});
