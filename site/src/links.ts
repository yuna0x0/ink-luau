import urls from './destinations.json';

export const ferryDemo = urls.demo;
export const creatorStore = urls.plugin;

/** The address of a page of this site, wherever the site is published. */
export const link = (path: string, locale?: string) =>
	`${import.meta.env.BASE_URL.replace(/\/$/, '')}/${locale ? `${locale}/` : ''}${path}`;
