// calendar.js: the Dashboard drawer's date, time and month.
export interface Cell {
    readonly day: number
    readonly inMonth: boolean
    readonly today: boolean
}

export interface Clock {
    readonly dd: string
    readonly mm: string
    readonly weekday: string
    readonly week: number
    readonly time: string
    readonly monthYear: string
    readonly cells: readonly Cell[]
}

export declare function now(): Clock;
