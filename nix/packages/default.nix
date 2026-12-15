{
  lib,
  nodejs,
  runCommand,
}:
let
  src = lib.fileset.toSource {
    root = ../..;
    fileset = lib.fileset.unions [
      ../../public
      ../../scripts/extension.js
      ../../src
    ];
  };
in
runCommand "chrome-extension-open-link-in-same-tab-popup-as-tab"
  {
    nativeBuildInputs = [ nodejs ];
    meta = {
      description = "Chrome extension: open links in the same tab, and popups as tabs";
      license = lib.licenses.mit;
    };
  }
  ''
    node ${src}/scripts/extension.js build --out "$out"
  ''
