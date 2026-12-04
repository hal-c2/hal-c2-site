pragma Singleton
import Ljos.Ui
import Ljos.Core

// What the site says that is the same on every page: where it stands,
// and where HAL-C2 lives.
Object {
    // Where the site stands below its address's root (scripts/build.mjs
    // writes the same into each page's head).
    readonly property string base: "/"
    readonly property string github: "https://github.com/hal-c2/hal-c2"
    readonly property string releases: "https://github.com/hal-c2/hal-c2/releases"
    readonly property string after: " — HAL-C2"
}
