{ pkgs, ... }:
{
  nixpkgs.hostPlatform = "aarch64-darwin";

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [ "polina" ];
  };

  programs.fish.enable = true;
  environment.shells = [ pkgs.fish ];

  users.knownUsers = [ "polina" ];
  users.users.polina = {
    uid = 501;
    shell = pkgs.fish;
  };

  system.stateVersion = 7;
}
