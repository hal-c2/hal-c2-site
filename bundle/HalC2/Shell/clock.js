.pragma library
// The time now, in ISO 8601: what flows.ts stamps a run and an edit with.
// It is JavaScript (clock.d.ts says its type) because ljos-web at the pin
// has no `Clock` yet, and a file of Ljós's API has no `Date`.
function now() {
    return new Date().toISOString()
}
