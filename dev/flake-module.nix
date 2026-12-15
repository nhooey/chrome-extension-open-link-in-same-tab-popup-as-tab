{
  inputs,
  self,
  ...
}:
{
  imports = [
    inputs.devshell.flakeModule
    inputs.treefmt-nix.flakeModule
  ];

  perSystem =
    {
      lib,
      pkgs,
      system,
      ...
    }:
    {
      # The extension's package and unit tests, run by Node's built-in runner:
      # no npm packages, so nothing to fetch.
      checks = {
        package = self.packages.${system}.default;
        tests =
          pkgs.runCommand "tests"
            {
              nativeBuildInputs = [ pkgs.nodejs ];
              src = lib.fileset.toSource {
                root = ../.;
                fileset = lib.fileset.unions [
                  ../public
                  ../scripts
                  ../src
                  ../tests
                ];
              };
            }
            ''
              cd "$src"
              node --test 'tests/unit/*.test.js'
              touch "$out"
            '';
      };

      # The project's commands live in one tool, `scripts/extension.js`,
      # run by the dev shell's Node.
      devshells.default = {
        name = "chrome-extension-open-link-in-same-tab-popup-as-tab";
        packages = [ pkgs.nodejs ];
        commands = [
          {
            category = "dev";
            name = "extension";
            help = "Build, test, or check the extension (extension --help)";
            command = ''exec ${lib.getExe pkgs.nodejs} "$PRJ_ROOT/scripts/extension.js" "$@"'';
          }
          {
            name = "check";
            help = "Run all flake checks";
            command = "nix flake check";
          }
          {
            name = "fmt";
            help = "Format the repository";
            command = "nix fmt";
          }
          {
            name = "update-flake";
            help = "Update flake inputs";
            command = "nix flake update";
          }
        ];
      };

      treefmt = {
        projectRootFile = "flake.nix";
        programs = {
          nixfmt.enable = true;
          prettier.enable = true;
        };
        settings.global.excludes = [
          ".agents/**"
          ".claude/**"
        ];
      };
    };
}
