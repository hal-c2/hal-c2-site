// What a shell keeps of its own (a collapsed sidebar, a widget's tab), by
// its objectName: a shell made again on coming back to it puts it back
// (Main.qml `keep` and `kept`).
const states = new Map<string, unknown>()

export function keep(name: string, state: unknown): void {
    states.set(name, state)
}

// What `name` kept, or nothing if it kept nothing.
export function kept(name: string): unknown {
    return states.get(name)
}
