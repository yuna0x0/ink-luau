import { makeProject } from "@motion-canvas/core";

import "./fonts";
import film from "./wide-film?scene";

export default makeProject({ name: "wide", scenes: [film] });
