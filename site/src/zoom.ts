import Panzoom from "@panzoom/panzoom";

export function enableZoom(shot: HTMLElement) {
	const link = shot.querySelector("a")!;
	const dialog = shot.querySelector("dialog")!;
	const stage = dialog.querySelector<HTMLElement>(".stage")!;
	const frame = dialog.querySelector<HTMLElement>(".frame")!;
	const button = (action: string) => dialog.querySelector<HTMLButtonElement>(`[data-action="${action}"]`)!;

	link.setAttribute("aria-haspopup", "dialog");
	link.addEventListener("click", (event) => {
		if (event.defaultPrevented || event.ctrlKey || event.metaKey || event.altKey || event.shiftKey || event.button) return;
		event.preventDefault();

		const image = link.querySelector("img")!.cloneNode() as HTMLImageElement;
		image.loading = "eager";
		image.draggable = false;
		frame.append(image);
		dialog.showModal();

		const maxScale = Math.max(4, Number(image.getAttribute("width")) / Math.max(1, frame.clientWidth));
		const zoom = Panzoom(image, {
			contain: "outside",
			overflow: "visible",
			minScale: 1,
			maxScale,
			step: Math.log(1.5),
			pinchAndPan: true,
		});
		const session = new AbortController();
		const { signal } = session;
		const fit = () => zoom.reset({ animate: false });
		const zoomIn = () => zoom.zoomIn({ animate: false });
		const zoomOut = () => zoom.zoomOut({ animate: false });
		const close = () => dialog.close();

		function update() {
			const scale = zoom.getScale();
			const fitted = scale <= 1.001;
			button("out").setAttribute("aria-disabled", String(fitted));
			button("fit").setAttribute("aria-disabled", String(fitted));
			button("in").setAttribute("aria-disabled", String(scale >= maxScale - 0.001));
			image.style.cursor = fitted ? "zoom-in" : "grab";
		}
		update();
		image.addEventListener("panzoomzoom", update, { signal });
		image.addEventListener("panzoomreset", update, { signal });
		button("out").addEventListener("click", zoomOut, { signal });
		button("in").addEventListener("click", zoomIn, { signal });
		button("fit").addEventListener("click", fit, { signal });
		button("close").addEventListener("click", close, { signal });
		stage.addEventListener("click", (e) => {
			if (e.target === stage) close();
			else if (zoom.getScale() <= 1.001) zoom.zoomToPoint(2, e);
		}, { signal });
		stage.addEventListener("wheel", (e) => zoom.zoomWithWheel(e), { passive: false, signal });
		dialog.addEventListener("keydown", (e) => {
			if (e.metaKey || e.ctrlKey || e.altKey) return;
			const distance = 80 / zoom.getScale();
			switch (e.key) {
				case "+": case "=": zoomIn(); break;
				case "-": zoomOut(); break;
				case "0": fit(); break;
				case "ArrowLeft": zoom.pan(distance, 0, { relative: true }); break;
				case "ArrowRight": zoom.pan(-distance, 0, { relative: true }); break;
				case "ArrowUp": zoom.pan(0, distance, { relative: true }); break;
				case "ArrowDown": zoom.pan(0, -distance, { relative: true }); break;
				default: return;
			}
			e.preventDefault();
		}, { signal });
		dialog.addEventListener("close", () => {
			session.abort();
			zoom.destroy();
			image.remove();
			link.focus({ preventScroll: true });
		}, { once: true });
	});
}
