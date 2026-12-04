// What the files in Ljós's API read of the script beside it (docs/DIALECT.md §5.1, ts-boundary).
//
// A page's source, for a loader: on the desktop its file's address; in
// the browser a function giving the import of its module, which
// ljos-web's loaders take as a source and the checker's `url` does not
// say yet. It is typed as the address it is on the desktop; it is only
// ever given to a loader, never read.
export type Source = string;

// Each page's own module.
export declare const landing: Source;
export declare const providers: Source;
export declare const shells: Source;
export declare const plugins: Source;
export declare const flows: Source;
export declare const download: Source;
// The page a route is, or "" for none.
export declare function pageOf(route: string): Source;
// The shell switcher's popover, and Ljós's own controls in the site's colours.
export declare const shellChoices: Source;
export declare const controlsLook: Source;
