{ pkgs, ... }: {
  wayland.windowManager.mango = {
    enable = true;
    systemd.enable = true;

    autostart_sh = ''
      systemctl --user import-environment PATH XDG_CURRENT_DESKTOP XDG_SESSION_TYPE WAYLAND_DISPLAY XDG_DATA_DIRS
      systemctl --user set-environment XDG_CURRENT_DESKTOP=mango
      systemctl --user restart xdg-desktop-portal
      awww-daemon &
      sleep 1
      # The centered clock is a background-layer surface; start it after the
      # wallpaper so the wallpaper does not cover it (it stays behind windows).
      systemctl --user restart amane-shell
      swaynotificationcenter &
      nm-applet --indicator &
      blueman-applet &
      otd-daemon &
      vicinae server &
      vicinae set theme stylix &
      export WLR_NO_HARDWARE_CURSORS=1
    '';

    settings = {
      # Input
      xkb_rules_layout = "us";
      sloppyfocus = 1;

      # Touchpad
      trackpad_natural_scrolling = 1;
      tap_to_click = 1;
      drag_lock = 1;
      trackpad_scroll_factor = 0.5;

      # Gaps & borders
      gappih = 5;
      gappiv = 5;
      gappoh = 10;
      gappov = 10;
      borderpx = 1;
      border_radius = 0;
      focuscolor = "0x00000000";

      # Misc
      focus_on_activate = 1;
      animations = 1;
      layer_animations = 1;
      animation_type_open = "zoom";
      animation_type_close = "slide";
      animation_duration_open = 200;
      animation_duration_close = 150;
      animation_duration_move = 250;
      animation_duration_tag = 150;
      tag_animation_direction = 1;

      # Scroller
      edge_scroller_pointer_focus = 0;

      # Layout cycling
      circle_layout = "scroller,tile,grid,monocle";

      # Scratchpad
      scratchpad_width_ratio = 0.8;
      scratchpad_height_ratio = 0.9;

      # Keybindings
      bind = [
        "SUPER,space,spawn,vicinae open"
        "SUPER,Return,spawn,kitty"
        "SUPER,w,killclient"
        "SUPER,m,quit"
        "SUPER,f,togglefullscreen"
        "SUPER,e,spawn,nautilus"

        "SUPER,h,focusdir,left"
        "SUPER,l,focusdir,right"
        "SUPER,j,focusdir,down"
        "SUPER,k,focusdir,up"

        "ALT,h,focusstack,prev"
        "ALT,l,focusstack,next"

        "SUPER+SHIFT,h,exchange_client,left"
        "SUPER+SHIFT,l,exchange_client,right"
        "SUPER+SHIFT,j,exchange_client,down"
        "SUPER+SHIFT,k,exchange_client,up"

        "SUPER,1,view,1"
        "SUPER,2,view,2"
        "SUPER,3,view,3"
        "SUPER,4,view,4"
        "SUPER,5,view,5"
        "SUPER,6,view,6"
        "SUPER,7,view,7"
        "SUPER,8,view,8"
        "SUPER,9,view,9"

        "SUPER+SHIFT,1,tag,1"
        "SUPER+SHIFT,2,tag,2"
        "SUPER+SHIFT,3,tag,3"
        "SUPER+SHIFT,4,tag,4"
        "SUPER+SHIFT,5,tag,5"
        "SUPER+SHIFT,6,tag,6"
        "SUPER+SHIFT,7,tag,7"
        "SUPER+SHIFT,8,tag,8"
        "SUPER+SHIFT,9,tag,9"

        "SUPER,b,spawn,systemctl --user restart amane-shell"
        "SUPER,n,switch_layout"
        "SUPER+SHIFT,n,switch_layout,prev"
        "SUPER,Tab,focusstack,next"
        "SUPER+SHIFT,Tab,focusstack,prev"
        "SUPER+SHIFT,space,togglefloating"
        "SUPER+SHIFT,m,setlayout,monocle"
        "SUPER+SHIFT,t,setlayout,tile"

        "SUPER,z,toggle_scratchpad"
        "SUPER,i,minimized"
        "SUPER+SHIFT,i,restore_minimized"
      ];

      mousebind = [
        "SUPER,btn_left,moveresize,curmove"
        "SUPER,btn_right,moveresize,curresize"
        "SUPER+ALT,btn_left,moveresize,curresize"
      ];
    };
  };
}
