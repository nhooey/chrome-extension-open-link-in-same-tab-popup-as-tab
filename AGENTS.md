# Open link in same tab, pop-up as tab

A Chrome extension (Manifest V2) that opens pop-up windows as tabs and makes links open in the same tab instead of a new one.

## Layout

- `public/`: static browser assets (`manifest.json`, `popup.html`, `icon48.png`, `icon128.png`).
- `src/background/UseOneWindow.js`: the background script that turns pop-up windows into tabs.
- `src/content/OpenInTheSameTab.js`: the content script that retargets `target="_blank"` links to the same tab.
- `src/popup/popup.js`: the options pop-up script, saving to `chrome.storage.sync`.
- `src/core.js`: the pure decisions the three scripts share, loaded before each of them.
- `src/defaults.json` and `src/settings.schema.json`: every setting at its default and its schema; `src/settings.js` loads the defaults, merges `chrome.storage.sync` values over them, and refuses unknown keys so no script carries a default of its own.
- `scripts/extension.js`: the `extension` command in the dev shell and the build helper that assembles `public/` and `src/`.
- `tests/`: Node unit tests under `tests/unit/` (`core.test.js`, `manifest.test.js`, `scripts.test.js`, `settings.test.js`, `tools.test.js`) and the fake `chrome` API and DOM helpers in `tests/helpers/extension.js`.
- `nix/packages/default.nix`: the exported Nix package derivation assembling `public/` and `src/`.
- `dev/`: the `flake-parts` development partition providing the devShell, checks, and `treefmt` formatter.
- `.agents/skills.yaml`: declarative project skill set for agent reconciliation.

## Build and test

`nix develop` puts the project's commands on `PATH`, listed by `menu`.

- `extension build [--out <dir>]`: assembles `public/` and `src/` into an unpacked extension directory (default `dist/`).
- `extension test [--only <text>]`: runs the Node tests in `tests/unit/`; `--only <text>` narrows them to matching files.
- `extension check`: runs `nix flake check`, which builds the package, runs the Node tests, and checks formatting.
- `extension --help`: lists the commands and their options.
- `nix build`: builds the unpacked extension directory into `result/`.

To try the extension in Chrome, build it with `extension build` or `nix build` and load `dist/` or `result/` as an unpacked extension at `chrome://extensions` with Developer mode on.
