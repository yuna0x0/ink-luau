// @ts-check

import starlight from "@astrojs/starlight";
import tailwindcss from "@tailwindcss/vite";
import { defineConfig } from "astro/config";

import ink from "./src/ink-grammar.mjs";

// The address of the published site, with its folder if it has one
const address = new URL(process.env.SITE_URL ?? "https://ink-luau.pages.dev");

export default defineConfig({
	site: address.origin,
	base: address.pathname,
	trailingSlash: "always",
	integrations: [
		starlight({
			title: "ink-luau",
			description:
				"A community-made port of ink, inkle's narrative scripting language, to Luau, for Roblox and standalone Luau runtimes.",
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
			components: {
				Header: "./src/components/Header.astro",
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
				{ label: "Playground", link: "playground/" },
				{ label: "Getting started", items: [{ autogenerate: { directory: "getting-started" } }] },
				{ label: "Guides", items: [{ autogenerate: { directory: "guides" } }] },
				{ label: "Roblox", items: [{ autogenerate: { directory: "roblox" } }] },
				{ label: "API reference", items: [{ autogenerate: { directory: "reference" } }] },
				{ label: "Contributing", items: [{ autogenerate: { directory: "contributing" } }] },
			],
		}),
	],
	vite: { plugins: [tailwindcss()] },
});
