/** The address of a page of this site, wherever the site is published. */
export const link = (path: string, locale?: string) =>
	`${import.meta.env.BASE_URL.replace(/\/$/, '')}/${locale ? `${locale}/` : ''}${path}`;
