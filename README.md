# Open link in same tab, pop-up as tab

A Chrome extension (Manifest V2) that moves pop-up windows into the active browser window as tabs and retargets `target="_blank"` links to open in the same tab.

## Quick start

- **Build unpacked extension:** run `nix build` (produces `result/`) or `node scripts/extension.js build` (produces `dist/`).
- **Load in Chrome:** open `chrome://extensions`, enable Developer mode, and load `result/` or `dist/` as an unpacked extension.
- **Run tests:** run `node --test 'tests/unit/*.test.js'` or `nix flake check`.

## Repository layout

- `public/`: `manifest.json`, `popup.html`, and PNG icons.
- `src/`: extension JavaScript modules (`background/`, `content/`, `popup/`, `core.js`, `settings.js`) and settings files (`defaults.json`, `settings.schema.json`).
- `scripts/`: the `extension` development CLI (`scripts/extension.js`).
- `tests/`: unit tests (`tests/unit/`) and fake Chrome/DOM helpers (`tests/helpers/`).
- `nix/`: exported Nix package derivation (`nix/packages/default.nix`).
- `dev/`: `flake-parts` development partition for devShells, checks, and formatting.

## License

Released under the [MIT License](LICENSE).
