// @ts-check

import { existsSync, readFileSync } from "node:fs";
import starlight from "@astrojs/starlight";
import tailwindcss from "@tailwindcss/vite";
import { defineConfig, passthroughImageService } from "astro/config";

import { headingIds } from "./src/heading-ids.mjs";
import ink from "./src/ink-grammar.mjs";
import { referenceGroups, referenceLabels } from "./src/reference.mjs";
import { languages } from "./src/languages.mjs";

// The address of the published site, with its folder if it has one
const address = new URL(process.env.SITE_URL ?? "https://ink-luau.yuna0x0.com");

const texts = Object.fromEntries(
	Object.values(languages).map(({ lang }) => {
		const file = new URL(`./src/content/i18n/${lang}.json`, import.meta.url);
		return [lang, existsSync(file) ? JSON.parse(readFileSync(file, "utf8")) : {}];
	}),
);

// A text of src/content/i18n in all languages, for the sidebar
const translated = (key) => ({
	label: texts.en[key],
	translations: Object.fromEntries(Object.entries(texts).map(([lang, text]) => [lang, text[key] ?? texts.en[key]])),
});

const group = (key, directory) => ({ ...translated(key), items: [{ autogenerate: { directory } }] });

export default defineConfig({
	site: address.origin,
	base: address.pathname,
	trailingSlash: "always",
	// The screenshots are WebP files of the right size already.
	image: { service: passthroughImageService() },
	integrations: [
		headingIds(),
		starlight({
			title: "ink-luau",
			description: texts.en["site.description"],
			defaultLocale: "root",
			locales: languages,
			favicon: "/favicon.svg",
			logo: {
				dark: "../assets/branding/ink-luau-icon-dark.svg",
				light: "../assets/branding/ink-luau-icon-light.svg",
				alt: "",
			},
			customCss: [
				"./src/styles/global.css",
				"@fontsource-variable/inter/wght.css",
				"@fontsource-variable/inter/wght-italic.css",
				"@fontsource-variable/jetbrains-mono/wght.css",
			],
			routeMiddleware: "./src/routeData.ts",
			components: {
				Header: "./src/components/Header.astro",
				Footer: "./src/components/Footer.astro",
				PageFrame: "./src/components/PageFrame.astro",
			},
			expressiveCode: {
				themes: ["vitesse-dark", "vitesse-light"],
				shiki: { langs: [ink] },
				styleOverrides: { borderRadius: "0.5rem" },
			},
			social: [{ icon: "github", label: "GitHub", href: "https://github.com/yuna0x0/ink-luau" }],
			editLink: { baseUrl: "https://github.com/yuna0x0/ink-luau/edit/main/site/" },
			sidebar: [
				{ ...translated("site.playground"), link: "playground/" },
				group("site.gettingStarted", "getting-started"),
				group("site.guides", "guides"),
				group("site.roblox", "roblox"),
				{
					...translated("site.reference"),
					items: [
						{ slug: "reference/overview", ...translated("site.apiOverview") },
						...referenceGroups.map(({ label, pages }) => ({
							...(label.startsWith("site.") ? translated(label) : { label }),
							items: pages.map((page) => ({
								slug: "reference/" + page,
								...(referenceLabels[page] ? translated(referenceLabels[page]) : {}),
							})),
						})),
					],
				},
				group("site.contributing", "contributing"),
			],
		}),
	],
	vite: { plugins: [tailwindcss()] },
});
