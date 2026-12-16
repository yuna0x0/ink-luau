import { makeProject } from "@motion-canvas/core";

import "./fonts";
import film from "./tall-film?scene";

export default makeProject({ name: "tall", scenes: [film] });
