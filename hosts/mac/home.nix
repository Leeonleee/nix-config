{ pkgs, pkgsUnstable, pkgsMaster, ... }:

{
  home.stateVersion = "26.05";

  # Home Manager uses the system package set, so disable its overlays.
  stylix.overlays.enable = false;

  imports = [
    ../../modules/home/profiles/development.nix
    ../../modules/home/profiles/general-use.nix
  ];

  programs.ssh.settings = {
    dev-nix = {
      HostName = "dev-nix";
      User = "leonl";
    };

    "framework leon-framework13" = {
      HostName = "leon-framework13";
      User = "leonl";
      ServerAliveInterval = 30;
      ServerAliveCountMax = 3;
      ExitOnForwardFailure = true;
    };

    ubuntu-server = {
      HostName = "ubuntu-server";
      User = "leonl";
    };

    hermes = {
      HostName = "hermes";
      User = "leonl";
    };

    pve = {
      HostName = "pve";
      User = "root";
    };

    l2v-dev = {
      HostName = "dev-nix";
      User = "leonl";
      ExitOnForwardFailure = true;
      ServerAliveInterval = 30;
      ServerAliveCountMax = 3;
      LocalForward = [
        "5173 [::1]:5173"
        "3000 127.0.0.1:3000"
        "54321 127.0.0.1:54321"
        "54322 127.0.0.1:54322"
        "54323 127.0.0.1:54323"
        "54324 127.0.0.1:54324"
      ];
    };
  };

  # Add packages and other Home Manager settings used only on macOS here.
  # home.packages = [
  #   pkgs.example-package
  #   pkgsUnstable.example-package
  #   pkgsMaster.example-package
  # ];
}
