// What the files in Ljós's API read of the script beside it (docs/DIALECT.md §5.1, ts-boundary).
// `href` (a route, or another site's address) as a link's `href` holds it.
export declare function at(base: string, href: string): string;
// Each `href` of `html` at the site's `base`.
export declare function linked(base: string, html: string): string;
// The site goes to its own routes with `go` (a route and its fragment),
// which says whether it did.
export declare function through(base: string, go: (to: string) => boolean): void;
// How far down the entry the browser is at was left, if it was.
export declare function left(): number | undefined;
// Keeps the offset the reader has come to rest at.
export declare function keep(offset: number): void;
// The tab says `title`.
export declare function titled(title: string | undefined): void;
export declare function go(address: string): void;
export declare function fromPage(route: string, href: string): string;
// A picture in rich text: `href` from the site's root.
export declare function picture(route: string, href: string, width: number, height: number, alt: string): string;
export declare function escape(text: string): string;
// `colour`, when given, is the link's colour in its style (nav.js says why).
export declare function anchor(address: string, label: string, underline: boolean, colour?: unknown): string;
export declare function inBrowser(): boolean;
// Puts `text` on the reader's clipboard: whether it could.
export declare function copy(text: string): boolean;
