// What the files in Ljós's API read of the script beside it (docs/DIALECT.md §5.1, ts-boundary).
//
// An example shell's source, for a loader: on the desktop its file's
// address; in the browser a function giving the import of its module,
// which ljos-web's loaders take as a source and the checker's `url` does
// not say yet. It is only ever given to a loader, never read.
export type Source = string;

// The source of HAL-C2's example shell in the folder `name`
// (bundle/HalC2/Examples/<name>/shell.qml), or "" for none.
export declare function source(name: string): Source;
