import "@fontsource-variable/inter";
import "@fontsource-variable/jetbrains-mono";

// The first frame needs the fonts already.
await Promise.all([
	document.fonts.load("800 40px 'Inter Variable'"),
	document.fonts.load("600 40px 'Inter Variable'"),
	document.fonts.load("500 40px 'JetBrains Mono Variable'"),
]);
