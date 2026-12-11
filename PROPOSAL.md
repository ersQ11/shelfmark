# Shelfmark project proposal

**User and purpose.** A student finds a book in Open Library and tracks reading progress, a target date and a note on their personal shelf.

| Feature | Owner | Screens |
|---|---|---|
| Catalogue | Adil Tusipov | Browse (loading, error, empty, results, cached results), book details (edition and external link) |
| Shelf | Adil Tusipov | My shelf (loading, error, empty, items), add/edit (validation, unsaved changes and saving) |
| Account | Adil Tusipov | Sign in (validation, authentication error and progress), settings (theme, filter and photo), About (version and environment) |

**Data.** Open Library supplies the catalogue via `/search.json`. A debug json-server fixture provides the `/shelf` CRUD resource. A hosted HTTPS JSON endpoint can be configured for a release. `Book` contains its work key, title, authors, nullable year and a nullable nested edition. `ShelfEntry` contains its ID, work key, saved title, status, pages read, target date and nullable note.

**Storage and device.** The session token uses secure storage. Theme, default shelf filter and the photo path use preferences. Catalogue cache and the profile photo use the app documents folder. The camera is requested only when the photo action is tapped.

**Demo ownership.** Adil demonstrates catalogue search and paging, add/edit/delete on the shelf, the auth gate and the settings screen.

**Risks.** If Open Library is unavailable, use the last saved result page or switch to the offline demo. If the shelf backend is unreachable, show the network error and Retry. The offline demo exercises the main flow without the backend.

**Instructor approval.** Pending.
