{ pkgs, ... }:

{
  # Niri：可滚动平铺 Wayland 合成器，NixOS 原生模块
  programs.niri.enable = true;

  # Noctalia：原生 Wayland 桌面壳（非 Quickshell），nixpkgs 原生模块
  programs.noctalia = {
    enable = true;
    recommendedServices.enable = true; # NetworkManager / bluetooth / upower / power-profiles-daemon
    systemd.enable = false;            # 由 Niri 的 spawn-at-startup 启动，避免 GNOME 会话里也启动
  };

  environment.systemPackages = with pkgs; [
    kitty
  ];
}
