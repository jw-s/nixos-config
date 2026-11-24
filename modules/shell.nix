{ pkgs, ... }:

{
  users.defaultUserShell = pkgs.zsh;
  environment.shells = with pkgs; [ zsh ];
  environment.localBinInPath = true;

  environment.systemPackages = with pkgs; [
    zsh-powerlevel10k
    meslo-lgs-nf # patched font recommended for powerlevel10k
  ];

  environment.shellAliases = {
    nbr = "sudo nixos-rebuild switch --flake ~/nixos-config#t480s";
  };

  # Only set $PLAN9 here; deliberately do NOT put plan9port's bin dir
  # anywhere in environment.variables.PATH. plan9port ships its own clones of
  # dozens of standard utilities (cat, grep, sed, diff, tar, ls, basename,
  # ...) and environment.variables.PATH replaces PATH wholesale rather than
  # appending to it, so doing that previously made plan9port's clones shadow
  # coreutils/GNU tools system-wide. Instead $PLAN9/bin is appended to the
  # *end* of PATH below, once the rest of PATH is already assembled, so
  # existing tools still resolve first and only plan9-exclusive commands
  # (acme, sam, rc, 9p, mk, ...) become directly runnable; anything that
  # collides is still reachable via `9 <cmd>` (plan9port's dispatcher, which
  # is the only thing it puts on PATH by default).
  environment.variables.PLAN9 = "${pkgs.plan9port}/plan9";
  environment.variables.EDITOR = "vim";
  environment.variables.BROWSER = "google-chrome";

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;
    shellInit = ''
      # Personal/user-installed binaries take priority over everything else
      # (so your own scripts/tools can override system ones); $PLAN9/bin
      # stays appended last, per the comment above.
      export PATH="$HOME/bin:$HOME/go/bin:$PATH:$PLAN9/bin"
    '';
    promptInit = ''
      source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme
      if [[ -r "''${XDG_CACHE_HOME:-''$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh" ]]; then
        source "''${XDG_CACHE_HOME:-''$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh"
      fi
      if command -v fzf-share >/dev/null; then
        source "$(fzf-share)/key-bindings.zsh"
        source "$(fzf-share)/completion.zsh"
      fi
    '';
    ohMyZsh = {
      enable = true;
      plugins = [ "git" ];
      theme = "robbyrussell";
    };
  };

  programs.tmux = {
    enable = true;
    plugins = with pkgs; [
      tmuxPlugins.resurrect # S-key for save, R-key for restore
      tmuxPlugins.continuum # Auto-save
    ];
    extraConfig = ''
      set -g @continuum-restore 'on' # Enable auto-restore
      set -g @continuum-save-interval '10' # Save every 10 minutes
    '';
  };

  programs.direnv.enable = true;
  programs.direnv.nix-direnv.enable = true;
}
