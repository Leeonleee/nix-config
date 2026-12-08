{ config, inputs, lib, pkgs, ... }:

let
  colors = config.lib.stylix.colors.withHashtag;
in
{
  imports = [
    inputs.rex.homeManagerModules.default
  ];

  programs.rex = {
    enable = true;
    # The server reads this, so connected clients get these bindings. Apply
    # changes to a running server with `rex config reload`.
    config = ./init.lua;
  };

  # On macOS the Rex app runs the server, and the module rejects services.rex.
  services.rex.enable = pkgs.stdenv.isLinux;

  # The declarative equivalent of `rex skill setup`, which cannot edit the
  # Home Manager-managed Claude settings. The skill is a stub that loads its
  # guide from the installed rex, so it follows Rex upgrades. The Mac's skill
  # directories are managed outside this repository.
  programs.claude-code = {
    skills = lib.mkIf pkgs.stdenv.isLinux {
      rex = ./SKILL.md;
    };

    settings.hooks.SessionStart = [
      {
        hooks = [
          {
            type = "command";
            command = "/bin/sh -c 'rex __internal session-start --agent claude --feature-session-naming=false 2>/dev/null || true'";
            timeout = 5;
          }
        ];
      }
    ];
  };

  # Pi, Codex, and OpenCode read skills from ~/.agents/skills.
  home.file.".agents/skills/rex/SKILL.md" = lib.mkIf pkgs.stdenv.isLinux {
    source = ./SKILL.md;
  };

  # Rex adds its SSH terminal fallback to ~/.ssh/config only when Home Manager
  # manages that file.
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
  };

  # Rex has no file-based theme setting. Import this Ghostty-format palette in
  # Rex for Mac (Settings > Themes > Import Theme), and re-import it after the
  # Stylix scheme changes. Colors match Stylix's Ghostty target.
  xdg.configFile."rex/themes/stylix" = lib.mkIf pkgs.stdenv.isDarwin {
    text = ''
      background = ${colors.base00}
      foreground = ${colors.base05}
      cursor-color = ${colors.base05}
      selection-background = ${colors.base02}
      selection-foreground = ${colors.base05}
      palette = 0=${colors.base00}
      palette = 1=${colors.base08}
      palette = 2=${colors.base0B}
      palette = 3=${colors.base0A}
      palette = 4=${colors.base0D}
      palette = 5=${colors.base0E}
      palette = 6=${colors.base0C}
      palette = 7=${colors.base05}
      palette = 8=${colors.base03}
      palette = 9=${colors.base08}
      palette = 10=${colors.base0B}
      palette = 11=${colors.base0A}
      palette = 12=${colors.base0D}
      palette = 13=${colors.base0E}
      palette = 14=${colors.base0C}
      palette = 15=${colors.base07}
    '';
  };
}
