{
  description = "Vis: A vi-like editor based on Plan 9's structural regular expressions";

  # Enable Git submodules in plugins/ directory
  inputs.self.submodules = true;
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { nixpkgs, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        buildInputs = with pkgs; [
          # Utils
          xxd tree-sitter
          # Lua
          lua lua-language-server
          # Shell scripting
          bash-language-server
          checkbashisms
        ];
        config = pkgs.stdenvNoCC.mkDerivation {
          pname = "nyanlauncher-vis-config";
          version = "1.0.0";
          src = ./.;
          installPhase = ''
            mkdir -p $out/etc/vis
            cp -r $src/. $out/etc/vis/
          '';
        };
        vis = pkgs.vis.overrideAttrs (oldAttrs: {
          postInstall = (oldAttrs.postInstall or "") + ''
            cat >> $out/share/vis/visrc.lua <<EOF
              package.path = package.path .. ";${config}/etc/vis/?.lua;${config}/etc/vis/?/init.lua"
              dofile("${config}/etc/vis/visrc.lua")
            EOF
          '';
        });
      in {
        packages.default = pkgs.buildEnv {
          name = "nyanlauncher-vis";
          pathsToLink = [ "/bin" "/share" "/etc" ];
          extraOutputsToInstall = [ "man" "doc" ];
          paths = [ vis config ] ++ buildInputs;
        };
        apps.default = {
          type = "app";
          program = "${vis}/bin/vis";
        };
      });
}
