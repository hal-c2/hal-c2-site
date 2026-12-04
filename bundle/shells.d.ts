// What the files in Ljós's API read of the script beside it (docs/DIALECT.md §5.1, ts-boundary).
// The shell the reader kept, or "" for none.
export declare function picked(): string;
export declare function keep(name: string): void;
// Calls `then(ms)` once the page has been taken over.
export declare function whenHydrated(then: (ms: number) => void): void;
// `change` as a view transition of `kind`; false where there are none.
export declare function swap(change: () => boolean, kind: string): boolean;
// The next shell is in: the swap waiting for it is let go.
export declare function arrive(): void;
export declare function shown(): void;
export declare function late(): boolean;
export declare function whenLate(then: () => void): void;
// Says on the page's root which shell is in.
export declare function showing(name: string): void;
