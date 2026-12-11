# Team

Local individual implementation by Adil Tusipov. Instructor approval of individual submission and a second contributor’s ownership/reviews are pending.

| Area | Owner | Reviewer |
|---|---|---|
| `lib/features/catalogue`, `test/features/catalogue` | Adil Tusipov | Pending |
| `lib/features/shelf`, `test/features/shelf` | Adil Tusipov | Pending |
| `lib/features/account`, `test/features/account` | Adil Tusipov | Pending |
| `lib/core/api`, `test/core/api` | Adil Tusipov | Pending |
| `lib/core/storage`, environment, UI, composition and release | Adil Tusipov | Pending |

**Workflow.** For a paired submission, open a feature branch and a PR reviewed by the partner before merging.

**Contributions.** Adil Tusipov owns the local implementation listed above. The submission repository and its `git shortlog -sn` output are pending. Partner reviews and contribution percentages are unverified.

**Catalogue API.** `https://openlibrary.org/search.json`.

**Shelf backend.** json-server 0.17.4 at `http://10.0.2.2:3000/shelf` in the Android emulator, using `mock/db.json`. For release set `SHELF_ORIGIN` to the hosted HTTPS server base.

**Decisions.** See [docs/decisions.md](docs/decisions.md).
