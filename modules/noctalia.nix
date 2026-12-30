{ ... }:

{
  # Noctalia 设置（Home Manager 模块会生成 ~/.config/noctalia/config.toml）
  programs.noctalia = {
    enable = true;
    systemd.enable = false; # 由 Niri 启动
    settings = {
      shell.polkit_agent = true;
      # 外观改动自动同步到 Noctalia Greeter 登录界面
      shell.greeter_sync.auto_sync = true;

      # 空闲行为：Noctalia 默认全部关闭，需要显式启用才会自动锁屏/熄屏。
      idle.behavior = {
        lock = {
          enabled = true;
          timeout = 1200;
          action = "lock";
        };
        "screen-off" = {
          enabled = true;
          timeout = 1200;
          # 手动锁屏后 10 秒熄屏；未锁屏时按上面的 1200 秒
          locked_timeout = 10;
          action = "screen_off";
        };
      };
    };
  };

  # Niri 配置：直接写 KDL，避免 Home Manager 的 KDL 生成器遗漏复杂节点
  wayland.windowManager.niri = {
    enable = true;
    enableDefaultConfig = false;
    extraConfig = ''
      spawn-at-startup "noctalia"
      spawn-at-startup "fcitx5" "-d"

      input {
          keyboard {
              xkb {
                  layout "us"
              }
          }
          touchpad {
              tap
              natural-scroll
          }
      }

      layout {
          gaps 12
          center-focused-column "never"
          default-column-width { proportion 0.5; }
          background-color "transparent"
          focus-ring {
              width 3
              active-color "#9ccbfb"
              inactive-color "#505050"
          }
          border { off; }
      }

      debug {
          honor-xdg-activation-with-invalid-serial
      }

      // 窗口圆角
      window-rule {
          geometry-corner-radius 16
          clip-to-geometry true
      }

      // Noctalia 设置窗口浮动
      window-rule {
          match app-id="dev.noctalia.Noctalia"
          open-floating true
          default-column-width { fixed 1080; }
          default-window-height { fixed 920; }
      }

      // Noctalia 壁纸/背景层放进 Niri overview 的 backdrop
      layer-rule {
          match namespace="^noctalia-wallpaper"
          place-within-backdrop true
      }
      layer-rule {
          match namespace="^noctalia-backdrop"
          place-within-backdrop true
      }

      binds {
          Mod+Shift+Slash { show-hotkey-overlay; }

          Mod+Return { spawn "kitty"; }
          Mod+Space { spawn-sh "noctalia msg panel-toggle launcher"; }
          Mod+S { spawn-sh "noctalia msg panel-toggle control-center"; }
          Mod+Shift+Comma { spawn-sh "noctalia msg settings-toggle"; }
          Mod+Alt+L { spawn-sh "noctalia msg session lock"; }

          Mod+Q repeat=false { close-window; }
          Mod+Shift+E { quit; }

          Mod+H { focus-column-left; }
          Mod+J { focus-window-down; }
          Mod+K { focus-window-up; }
          Mod+L { focus-column-right; }
          Mod+Left { focus-column-left; }
          Mod+Down { focus-window-down; }
          Mod+Up { focus-window-up; }
          Mod+Right { focus-column-right; }

          Mod+Ctrl+H { move-column-left; }
          Mod+Ctrl+J { move-window-down; }
          Mod+Ctrl+K { move-window-up; }
          Mod+Ctrl+L { move-column-right; }

          Mod+Shift+H { focus-monitor-left; }
          Mod+Shift+J { focus-monitor-down; }
          Mod+Shift+K { focus-monitor-up; }
          Mod+Shift+L { focus-monitor-right; }

          Mod+U { focus-workspace-down; }
          Mod+I { focus-workspace-up; }
          Mod+Page_Down { focus-workspace-down; }
          Mod+Page_Up { focus-workspace-up; }
          Mod+Shift+U { move-column-to-workspace-down; }
          Mod+Shift+I { move-column-to-workspace-up; }

          Mod+WheelScrollDown cooldown-ms=150 { focus-workspace-down; }
          Mod+WheelScrollUp cooldown-ms=150 { focus-workspace-up; }
          Mod+Ctrl+WheelScrollDown cooldown-ms=150 { move-column-to-workspace-down; }
          Mod+Ctrl+WheelScrollUp cooldown-ms=150 { move-column-to-workspace-up; }
          Mod+WheelScrollRight { focus-column-right; }
          Mod+WheelScrollLeft { focus-column-left; }
          Mod+Ctrl+WheelScrollRight { move-column-right; }
          Mod+Ctrl+WheelScrollLeft { move-column-left; }

          Mod+R { switch-preset-column-width; }
          Mod+Shift+R { switch-preset-column-width-back; }
          Mod+F { maximize-column; }
          Mod+M { maximize-window-to-edges; }
          Mod+Shift+F { fullscreen-window; }
          Mod+C { center-column; }

          Mod+V { toggle-window-floating; }
          Mod+Shift+V { switch-focus-between-floating-and-tiling; }
          Mod+W { toggle-column-tabbed-display; }
          Mod+Comma { consume-window-into-column; }
          Mod+Period { expel-window-from-column; }
          Mod+BracketLeft { consume-or-expel-window-left; }
          Mod+BracketRight { consume-or-expel-window-right; }

          XF86AudioRaiseVolume allow-when-locked=true { spawn-sh "noctalia msg volume-up"; }
          XF86AudioLowerVolume allow-when-locked=true { spawn-sh "noctalia msg volume-down"; }
          XF86AudioMute allow-when-locked=true { spawn-sh "noctalia msg volume-mute"; }
          XF86MonBrightnessUp allow-when-locked=true { spawn-sh "noctalia msg brightness-up"; }
          XF86MonBrightnessDown allow-when-locked=true { spawn-sh "noctalia msg brightness-down"; }
      }
    '';
  };
}
