import { defineRouteMiddleware } from '@astrojs/starlight/route-data';
import urls from './destinations.json';

export const onRequest = defineRouteMiddleware(({ locals }) => {
	const { data } = locals.starlightRoute.entry;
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
