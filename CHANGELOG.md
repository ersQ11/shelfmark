# Changelog

## 1.1.1+3

- Load saved theme and filter before starting the widget tree and keep raw session tokens inside the storage and HTTP layers.
- Keep catalogue author lists immutable and restrict request and parsing logs to debug builds.
- Split screen state into separate files and cover duplicate Save taps, the wide shelf layout and form scrolling with the keyboard open in offline widget tests.

## 1.1.0+2

- Send search terms and page numbers to Open Library and preserve the last successful page across restarts.
- Show the saved query and its timestamp when offline, even if the pending query differs.
- Add adaptive catalogue and shelf layouts, dark mode, and explicit network and HTTP error states.
- Exercise login, search, retry, book details, creation, editing and deletion with offline tests.

## 1.0.0+1

- Initial Shelfmark milestone configuration with the demo sign-in, browsing, book details, reading shelf and editor.
- Add the account settings, About screen and Android signing configuration.

See [GitHub Releases](https://github.com/ersQ11/shelfmark/releases) for the Android APKs and [release verification](docs/release-verification.md) for device checks.
