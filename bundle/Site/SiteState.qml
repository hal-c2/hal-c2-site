pragma Singleton
import Ljos.Ui
import Ljos.Core
import "../site.ts" as S

// The site as a page may ask of it: `site` is Main (its router, the
// reader's preferences and the theme), set once the application is made.
// A page that leads somewhere asks `SiteState.site.router.go("/shells/")`.
Object {
    property S.Site site
}
