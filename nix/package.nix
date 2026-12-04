{ lib, stdenvNoCC, makeWrapper, jq, vimUtils }:
let
  version = "0.1.0";
  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [ ../bin ../rex ../herdr ../tmux ../LICENSE ];
  };
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "pane-nav";
  inherit version src;
  nativeBuildInputs = [ makeWrapper ];
  dontBuild = true;

  # The repo layout is kept under share/pane-nav, so the herdr plugin directory, the tmux
  # snippet and the Rex Lua files can be used from there.
  installPhase = ''
    runHook preInstall
    share=$out/share/pane-nav
    mkdir -p $share $out/bin
    cp -r bin rex herdr tmux LICENSE $share/

    substituteInPlace $share/bin/pane-nav --replace-fail '@ROOT@' "$share"
    makeWrapper $share/bin/pane-nav $out/bin/pane-nav --prefix PATH : ${lib.makeBinPath [ jq ]}

    substituteInPlace $share/herdr/navigate.sh \
      --replace-fail '@PANE_NAV@' "$out/bin/pane-nav" \
      --replace-fail '@JQ_PATH@' "${lib.makeBinPath [ jq ]}"
    substituteInPlace $share/tmux/pane-nav.tmux --replace-fail '@PANE_NAV@' "$out/bin/pane-nav"
    runHook postInstall
  '';

  passthru = {
    # The Neovim plugin, for programs.neovim.plugins or nixvim's extraPlugins.
    nvim = vimUtils.buildVimPlugin {
      pname = "pane-nav-nvim";
      inherit version;
      src = ../nvim;
    };
    herdrPlugin = "${finalAttrs.finalPackage}/share/pane-nav/herdr";
    tmuxConf = "${finalAttrs.finalPackage}/share/pane-nav/tmux/pane-nav.tmux";
    rexKeys = "${finalAttrs.finalPackage}/share/pane-nav/rex/keys.lua";
  };

  meta = {
    description = "Ctrl+h/j/k/l across Neovim splits and herdr, tmux and Rex panes";
    homepage = "https://github.com/t0m0h1de/pane-nav";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
    mainProgram = "pane-nav";
  };
})
