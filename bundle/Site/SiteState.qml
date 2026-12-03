pragma Singleton
pragma Scripts: JavaScript
import Ljos.Ui
import Ljos.Core

// The site as a page may ask of it: `site` is Main (its router, the
// reader's preferences and the theme), set once the application is made.
// A page that offers to switch the shell asks
// `SiteState.site.preferences.setShell("glass")`; one that leads
// somewhere asks `SiteState.site.router.go("/shells/")`.
Object {
    property unknown site: null
}
