{ config, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    pkgs.unityhub
    godot
  ];
}
