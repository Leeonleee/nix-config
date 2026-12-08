{ inputs, pkgs, ... }:

{
  imports = [
    inputs.rex.homeManagerModules.default
  ];

  programs.rex.enable = true;

  # On macOS the Rex app runs the server, and the module rejects services.rex.
  services.rex.enable = pkgs.stdenv.isLinux;

  # Rex adds its SSH terminal fallback to ~/.ssh/config only when Home Manager
  # manages that file.
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
  };
}
