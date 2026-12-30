{ config, inputs, pkgs, ... }:

{
  # --- hostname ---
  networking.hostName = "xiaomi-notebook";

  # OpenGL
  hardware.graphics.enable = true;

  # 加载驱动
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    prime = {
      offload.enable = true;
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = false;
    open = false;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
  };

  # 指纹识别
  services.fprintd = {
    enable = false;
    package = inputs.nur-rxda.packages.${pkgs.stdenv.hostPlatform.system}.fprintd;
  };
  # 关闭sudo的指纹
  security.pam.services.sudo.fprintAuth = false;

  # 系统版本 (千万别删)
  system.stateVersion = "26.11";
}
