// What the files in Ljós's API read of the script beside it (docs/DIALECT.md §5.1, ts-boundary).
//
// A shell's source, for a ShellLoader: on the desktop its file's address;
// in the browser a function giving the import of its module, which
// ljos-web's loaders take as a source and the checker's `url` does not
// say yet. It is typed as the address it is on the desktop; it is only
// ever given to a loader, never read.
export type Source = string;

// The source of the shell `framed` names: one of the site's own that
// comes when first picked, or `hal`, the one every page is written in.
export declare function source(framed: string, hal: unknown): Source;
