import { defineRouteMiddleware } from '@astrojs/starlight/route-data';
import urls from './destinations.json';

export const onRequest = defineRouteMiddleware(({ locals }) => {
	const route = locals.starlightRoute;
	const inReference = /(^|\/)reference\//.test(route.id);
	// Keep the module list in view while reading the API, and fold it on guide pages.
	route.sidebar = route.sidebar.map((item) => {
		if (item.type !== 'group') return item;
		const isReference = item.label === locals.t('site.reference');
		return { ...item, collapsed: isReference !== inReference };
	});

	const { data } = route.entry;
	const { hero } = data;
	if (!hero || hero.actions.some(({ link }) => link === urls.trailer)) return;

	data.hero = {
		...hero,
		actions: [...hero.actions, {
			text: `${locals.t('site.trailer')} (0:40)`,
			link: urls.trailer,
			variant: 'minimal',
			icon: { type: 'icon', name: 'youtube' },
			attrs: { 'data-trailer-link': '', iconPlacement: 'start' },
		}],
	};
});
