{
  description = "Vis: A vi-like editor based on Plan 9's structural regular expressions";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { nixpkgs, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        nativeBuildInputs = with pkgs; [ # build-time dependencies
        ];
        buildInputs = with pkgs; [ # runtime dependencies
          vis
          # Utils
          xxd tree-sitter
          # Lua
          lua lua-language-server luarocks
          # Nix
          nixd nixdoc
          # Shell Scripting
          bash-language-server
          checkbashisms
        ];
        config = pkgs.stdenvNoCC.mkDerivation {
          pname = "nyanlauncher-vis-config";
          version = "1.0.0";
          src = ./.;
          installPhase = ''
            mkdir -p $out/etc/vis
            cp -r $src/. $out/etc/vis
          '';
        };
      in {
        packages.default = pkgs.buildEnv {
          name = "nyanlauncher-vis";
          pathsToLink = [ "/bin" "/share" "/etc" ];
          extraOutputsToInstall = [ "man" "doc" ];
          paths = buildInputs ++ [ config ];
        };
        devShells.default = pkgs.mkShell { inherit nativeBuildInputs buildInputs; };
      });
}
