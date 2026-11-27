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
        buildInputs = with pkgs; [ # runtime dependencies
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
        vis = pkgs.symlinkJoin {
          name = "nyanlauncher-vis";
          paths = [ pkgs.vis ];

          nativeBuildInputs = [ pkgs.makeWrapper ];

          # Replace the default visrc.lua with my own
          postBuild = ''
            rm $out/share/vis/visrc.lua
            ln -s ${config}/etc/vis/visrc.lua $out/share/vis/visrc.lua
          '';
        };
      in {
        packages.default = pkgs.buildEnv {
          name = "nyanlauncher-vis";
          pathsToLink = [ "/bin" "/share" "/etc" ];
          extraOutputsToInstall = [ "man" "doc" ];
          paths = [ vis config ] ++ buildInputs;
        };
        apps.default = {
          type = "app";
          program = "${pkgs.writeShellScriptBin "vis" ''
            export VIS_PATH="${config}/etc/vis"
            exec ${pkgs.vis}/bin/vis "$@"
          ''}/bin/vis";
        };
      });
}
