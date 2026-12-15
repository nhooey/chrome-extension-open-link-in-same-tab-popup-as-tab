const test = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const os = require("node:os");
const path = require("node:path");
const {
  manifest,
  readExtensionFile,
  root,
} = require("../helpers/extension.js");
const { assemble } = require("../../scripts/extension.js");

function referencedFiles(m) {
  return [
    ...m.background.scripts,
    ...m.content_scripts.flatMap((c) => c.js),
    m.browser_action.default_popup,
    m.browser_action.default_icon,
    ...Object.values(m.icons),
  ];
}

test("every file the manifest names exists in the assembled extension", () => {
  const outDir = fs.mkdtempSync(
    path.join(os.tmpdir(), "extension-manifest-test-"),
  );
  try {
    assemble(root, outDir);
    const assembledManifest = JSON.parse(
      fs.readFileSync(path.join(outDir, "manifest.json"), "utf8"),
    );
    for (const file of referencedFiles(assembledManifest)) {
      assert.ok(
        fs.existsSync(path.join(outDir, file)),
        `${file} is missing from assembled output`,
      );
    }
    for (const file of assembledManifest.web_accessible_resources) {
      assert.ok(
        fs.existsSync(path.join(outDir, file)),
        `${file} is missing from assembled output`,
      );
    }
  } finally {
    fs.rmSync(outDir, { recursive: true, force: true });
  }
});

test("core.js and settings.js load before the background and content scripts", () => {
  const m = manifest();
  assert.deepEqual(m.background.scripts, [
    "core.js",
    "settings.js",
    "background/UseOneWindow.js",
  ]);
  for (const c of m.content_scripts) {
    assert.deepEqual(c.js.slice(0, 2), ["core.js", "settings.js"]);
  }
});

test("popup.html loads core.js and settings.js before popup/popup.js", () => {
  const scripts = [
    ...readExtensionFile("popup.html").matchAll(/<script src="([^"]+)"/g),
  ].map((match) => match[1]);
  assert.deepEqual(scripts, ["core.js", "settings.js", "popup/popup.js"]);
});

test("content scripts may fetch the settings files", () => {
  // A content script fetches as the page does, so Chrome serves it only
  // the extension's web-accessible files.
  for (const file of ["defaults.json", "settings.schema.json"]) {
    assert.ok(
      fs.existsSync(path.join(root, "src", file)),
      `${file} is missing`,
    );
    assert.ok(manifest().web_accessible_resources.includes(file), file);
  }
});
