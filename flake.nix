{
  description = "Ctrl+h/j/k/l across Neovim splits and herdr, tmux and Rex panes";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: rec {
        pane-nav = pkgs.callPackage ./nix/package.nix { };
        pane-nav-nvim = pane-nav.nvim;
        default = pane-nav;
      });

      homeManagerModules.default = import ./nix/hm-module.nix self;
      homeModules.default = self.homeManagerModules.default;

      checks = forAllSystems (pkgs: {
        shellcheck = pkgs.runCommand "pane-nav-shellcheck" { nativeBuildInputs = [ pkgs.shellcheck ]; } ''
          shellcheck ${./bin/pane-nav} ${./herdr/navigate.sh}
          touch $out
        '';
        package = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
      });

      formatter = forAllSystems (pkgs: pkgs.nixpkgs-fmt);
    };
}
