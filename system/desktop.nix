{ pkgs, lib, ... }:

{
  # --- GNOME 桌面 ---
  services.xserver.enable = true;
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # GNOME Keyring (密码环)
  services.gnome.gnome-keyring.enable = true;
  services.gnome.core-apps.enable = true;

  # 键盘布局
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # --- 音频 (Pipewire) ---
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # --- 打印 ---
  services.printing.enable = true;

  # Enable the GNOME RDP components
  services.gnome.gnome-remote-desktop.enable = true;

  # Ensure the service starts automatically at boot so the settings panel appears
  systemd.services.gnome-remote-desktop = {
    wantedBy = [ "graphical.target" ];
  };

  # Open the default RDP port (3389)
  networking.firewall.allowedTCPPorts = [
    3389
    8080
  ];

  # Disable autologin to avoid session conflicts
  services.displayManager.autoLogin.enable = false;
  services.getty.autologinUser = null;

  # GDM 登录界面空闲后会熄屏并自动挂起。通过 HDMI KVM 切换器切走再切回时，
  # N100 的 i915 驱动从挂起/熄屏恢复后可能只剩黑屏和鼠标指针。
  # 关闭登录界面的自动挂起、熄屏和锁屏，让 GDM 始终保持可显示状态。
  services.displayManager.gdm.autoSuspend = false;
  programs.dconf.profiles.gdm.databases = lib.mkBefore [
    {
      settings = {
        "org/gnome/desktop/session" = {
          idle-delay = lib.gvariant.mkUint32 0;
        };
        "org/gnome/settings-daemon/plugins/power" = {
          idle-dim = false;
          sleep-inactive-ac-type = "nothing";
          sleep-inactive-ac-timeout = lib.gvariant.mkInt32 0;
          sleep-inactive-battery-type = "nothing";
          sleep-inactive-battery-timeout = lib.gvariant.mkInt32 0;
        };
        "org/gnome/desktop/screensaver" = {
          idle-activation-enabled = false;
          lock-enabled = false;
        };
      };
    }
  ];

  # --- Nautilus / 文件管理器 ---
  # 在 Nautilus 右键菜单中添加 "在 VS Code 中打开" 选项
  environment.systemPackages = with pkgs; [ code-nautilus nautilus-python ];
}
