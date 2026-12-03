// Where an item stands, of what `mapToItem` answered: its answer has no
// type in the API (a point or a rectangle, by what it is given), so this
// reads its `y`.
export function topOf(point: unknown): number {
    return typeof point === "object" && point !== null && "y" in point && typeof point.y === "number" ? point.y : 0;
}
