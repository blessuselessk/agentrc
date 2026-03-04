{
  description = "agentrc — set up repositories for AI-assisted development";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        agentrc = pkgs.buildNpmPackage {
          pname = "agentrc";
          version = "2.0.0";
          src = ./.;

          npmDepsHash = "sha256-Ka4GgaUVvkJ/UtjJr0z67wzcaz9FsgBo7mxISL7fuvM=";
          dontNpmBuild = false;

          nativeBuildInputs = [ pkgs.makeWrapper ];

          buildPhase = ''
            npm run build
          '';

          installPhase = ''
            mkdir -p $out/lib/agentrc $out/bin
            cp -r dist $out/lib/agentrc/
            cp -r node_modules $out/lib/agentrc/
            cp package.json $out/lib/agentrc/

            makeWrapper ${pkgs.nodejs}/bin/node $out/bin/agentrc \
              --add-flags "$out/lib/agentrc/dist/index.js"
          '';

          meta = {
            description = "Set up repositories for AI-assisted development";
            license = pkgs.lib.licenses.mit;
            mainProgram = "agentrc";
          };
        };
      in
      {
        packages = {
          default = agentrc;
          agentrc = agentrc;
        };

        apps = {
          # Default: run the TUI
          default = {
            type = "app";
            program = "${agentrc}/bin/agentrc";
          };

          # nix run .#init — interactive repo setup
          init = {
            type = "app";
            program = pkgs.lib.getExe (
              pkgs.writeShellScriptBin "agentrc-init" ''
                exec ${agentrc}/bin/agentrc init "$@"
              ''
            );
          };

          # nix run .#analyze — detect languages, frameworks, monorepo structure
          analyze = {
            type = "app";
            program = pkgs.lib.getExe (
              pkgs.writeShellScriptBin "agentrc-analyze" ''
                exec ${agentrc}/bin/agentrc analyze "$@"
              ''
            );
          };

          # nix run .#generate — generate instructions, agents, mcp, or vscode configs
          generate = {
            type = "app";
            program = pkgs.lib.getExe (
              pkgs.writeShellScriptBin "agentrc-generate" ''
                exec ${agentrc}/bin/agentrc generate "$@"
              ''
            );
          };

          # nix run .#eval — compare AI responses with and without instructions
          eval = {
            type = "app";
            program = pkgs.lib.getExe (
              pkgs.writeShellScriptBin "agentrc-eval" ''
                exec ${agentrc}/bin/agentrc eval "$@"
              ''
            );
          };

          # nix run .#readiness — AI readiness assessment
          readiness = {
            type = "app";
            program = pkgs.lib.getExe (
              pkgs.writeShellScriptBin "agentrc-readiness" ''
                exec ${agentrc}/bin/agentrc readiness "$@"
              ''
            );
          };

          # nix run .#pr — create a PR with generated configs
          pr = {
            type = "app";
            program = pkgs.lib.getExe (
              pkgs.writeShellScriptBin "agentrc-pr" ''
                exec ${agentrc}/bin/agentrc pr "$@"
              ''
            );
          };

          # nix run .#batch — batch process multiple repos
          batch = {
            type = "app";
            program = pkgs.lib.getExe (
              pkgs.writeShellScriptBin "agentrc-batch" ''
                exec ${agentrc}/bin/agentrc batch "$@"
              ''
            );
          };

          # nix run .#instructions — generate copilot instructions
          instructions = {
            type = "app";
            program = pkgs.lib.getExe (
              pkgs.writeShellScriptBin "agentrc-instructions" ''
                exec ${agentrc}/bin/agentrc instructions "$@"
              ''
            );
          };

          # nix run .#batch-readiness — batch AI readiness report for multiple repos
          batch-readiness = {
            type = "app";
            program = pkgs.lib.getExe (
              pkgs.writeShellScriptBin "agentrc-batch-readiness" ''
                exec ${agentrc}/bin/agentrc batch-readiness "$@"
              ''
            );
          };

          # nix run .#tui — interactive terminal UI
          tui = {
            type = "app";
            program = pkgs.lib.getExe (
              pkgs.writeShellScriptBin "agentrc-tui" ''
                exec ${agentrc}/bin/agentrc tui "$@"
              ''
            );
          };
        };

        devShells.default = pkgs.mkShell {
          buildInputs = [
            pkgs.nodejs
            pkgs.nodePackages.npm
          ];
        };
      }
    );
}
