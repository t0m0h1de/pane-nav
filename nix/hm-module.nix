self:
{ config, lib, pkgs, options, ... }:
let
  cfg = config.programs.pane-nav;
  # The Rex part needs the Rex home-manager module (programs.rex), which is not part of
  # home-manager itself. Only touch it when that module is imported.
  hasRex = options ? programs && options.programs ? rex;
in
{
  options.programs.pane-nav = {
    enable = lib.mkEnableOption "pane-nav, Ctrl+h/j/k/l across Neovim, herdr, tmux and Rex panes";

    package = lib.mkOption {
      type = lib.types.package;
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
      defaultText = lib.literalExpression "pane-nav.packages.\${system}.default";
      description = "The pane-nav package.";
    };

    tmux.enable = lib.mkOption {
      type = lib.types.bool;
      default = config.programs.tmux.enable;
      defaultText = lib.literalExpression "config.programs.tmux.enable";
      description = "Add the Ctrl+h/j/k/l bindings to programs.tmux.extraConfig.";
    };

    rex.enable = lib.mkOption {
      type = lib.types.bool;
      default = hasRex && config.programs.rex.enable;
      defaultText = lib.literalExpression "config.programs.rex.enable (when the Rex module is imported)";
      description = "Add the Ctrl+h/j/k/l bindings to programs.rex.config (~/.config/rex/init.lua).";
    };

    herdr = {
      enable = lib.mkEnableOption ''
        registering pane-nav's herdr plugin on activation (`herdr plugin link`).
        Bind the keys yourself in herdr's config.toml:
        `[[keys.command]] key = "ctrl+h"`, `type = "plugin_action"`, `command = "pane-nav.left"`, and so on'';
      package = lib.mkPackageOption pkgs "herdr" { };
    };
  };

  config = lib.mkIf cfg.enable (lib.mkMerge [
    { home.packages = [ cfg.package ]; }

    # Read the snippets from the flake's source, not from the built package: reading a build
    # output while evaluating (import from derivation) would need a builder for the target
    # system, which breaks evaluating another system's configuration.
    (lib.mkIf cfg.tmux.enable {
      programs.tmux.extraConfig = lib.mkAfter ("\n" + builtins.replaceStrings
        [ "@PANE_NAV@" ] [ (lib.getExe cfg.package) ]
        (builtins.readFile "${self}/tmux/pane-nav.tmux"));
    })

    (lib.optionalAttrs hasRex (lib.mkIf cfg.rex.enable {
      programs.rex.config = lib.mkAfter (builtins.readFile "${self}/rex/keys.lua");
    }))

    (lib.mkIf cfg.herdr.enable {
      # herdr keeps plugin registrations in its own plugins.json, so link on every activation.
      # Unlink first: linking alone keeps an existing id pointing at the old store path.
      # The herdr server may not be running; this is best effort.
      home.activation.paneNavHerdrPlugin = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        ${lib.getExe cfg.herdr.package} plugin unlink pane-nav > /dev/null 2>&1 || true
        ${lib.getExe cfg.herdr.package} plugin link "${cfg.package.herdrPlugin}" > /dev/null 2>&1 || true
      '';
    })
  ]);
}
