{ pkgs, config, lib, ... }:

{
  # --- GNOME 桌面 ---
  services.xserver.enable = true;
  services.desktopManager.gnome.enable = true;

  # --- 登录界面：Noctalia Greeter (greetd) ---
  # GDM 的 greeter 本身就是 GNOME Shell；换成 Noctalia Greeter 后登录界面与
  # Niri + Noctalia 桌面风格一致。模块会自动启用 greetd。
  services.displayManager.noctalia-greeter = {
    enable = true;
    settings = {
      session.default = "Niri";
      keyboard = {
        layout = "us";
        numlock = true;
      };
      cursor.size = 24;
      # 登录界面空闲后不熄屏（EQ12 上 i915 从熄屏恢复可能黑屏）
      idle.timeout = 0;
    };
    cursorTheme = {
      package = pkgs.adwaita-icon-theme;
      name = "Adwaita";
    };
    # 允许 Noctalia 同步外观到登录界面（Polkit 免密）
    passwordlessSyncUsers = [ "rxda" ];
  };

  # greetd 不继承用户会话的 XDG_DATA_DIRS；显式把已安装的 Wayland 会话
  # （Niri / GNOME）目录传进去，登录界面才能列出所有会话。
  systemd.services.greetd.environment.XDG_DATA_DIRS =
    "${config.services.displayManager.sessionData.desktops}/share";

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

  # --- Nautilus / 文件管理器 ---
  # 在 Nautilus 右键菜单中添加 "在 VS Code 中打开" 选项
  environment.systemPackages = with pkgs; [ code-nautilus nautilus-python ];
}
