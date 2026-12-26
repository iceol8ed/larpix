{ inputs, ... }:
{
  flake.modules.homeManager.mango = { pkgs, config, ... }: {
    imports = [ inputs.mango.hmModules.mango ];

    home.packages = [ pkgs.swaybg ];

    wayland.windowManager.mango = {
      enable = true;

      systemd.variables = [
        "DISPLAY"
        "WAYLAND_DISPLAY"
        "XDG_CURRENT_DESKTOP"
        "XDG_SESSION_TYPE"
        "NIXOS_OZONE_WL"
        "XCURSOR_THEME"
        "XCURSOR_SIZE"
      ];

      autostart_sh = ''
        ${pkgs.swaybg}/bin/swaybg -i ${../../wallpapers/hands.png} -m fill &
      '';

      settings = {
        gap_inner_horizontal = 0;
        gap_inner_vertical = 0;
        gap_outer_horizontal = 0;
        gap_outer_vertical = 0;
        border_px = 0;
        drop_color = "0xFFFFFF22";
        animations = 0;
        layer_animations = 0;

        cursor_theme = config.home.pointerCursor.name;
        cursor_size = config.home.pointerCursor.size;

        trackpad_natural_scrolling = 1;
        mouse_natural_scrolling = 1;
        trackpad_disable_while_typing = 0;
        tap_to_click = 0;

        xkb_rules_layout = "us,gr";
        xkb_rules_options = "grp:toggle";
        axis_scroll_factor = 0.75;
        trackpad_scroll_factor = 0.75;

        tag_rule = map (id: "id:${toString id},layout_name:dwindle") (pkgs.lib.range 1 5);

        window_rule = [
          "is_named_scratchpad:1,width:1280,height:800,app_id:foot-impala"
          "is_named_scratchpad:1,width:1280,height:800,app_id:foot-bluetui"
          "is_named_scratchpad:1,width:1280,height:800,app_id:foot-wiremix"
          "is_floating:1,width:1280,height:800,app_id:foot-yazi"
        ];

        bind = [
          "SUPER,q,killclient"
          "SUPER,Escape,spawn,power-menu"

          "SUPER,Return,spawn,foot"
          "SUPER,f,spawn,foot -e yazi"
          "SUPER,b,spawn,helium"
          "SUPER+SHIFT,b,spawn,helium --incognito"
          "SUPER+SHIFT,a,spawn,foot -e opencode"

          "SUPER,space,spawn,app-menu"
          "ALT,space,spawn,calc-menu"
          "SUPER+SHIFT,v,spawn,clip-menu"
          "SUPER,p,spawn,screenshot-area"
          "SUPER+SHIFT,p,spawn,screenshot-full"

          "SUPER,c,spawn,uni-copy"
          "SUPER,v,spawn,uni-paste"

          "SUPER,w,spawn,wtype -M ctrl -k w -m ctrl"
          "SUPER,t,spawn,wtype -M ctrl -k t -m ctrl"
          "SUPER,a,spawn,wtype -M ctrl -k a -m ctrl"

          "NONE,XF86PowerOff,spawn,power-menu"

          "NONE,XF86AudioPrev,spawn,playerctl previous"
          "NONE,XF86AudioPlay,spawn,playerctl play-pause"
          "NONE,XF86AudioNext,spawn,playerctl next"
          "NONE,XF86AudioMute,spawn,volume-step mute"
          "NONE,XF86AudioLowerVolume,spawn,volume-step down"
          "NONE,XF86AudioRaiseVolume,spawn,volume-step up"

          "ALT,w,toggle_named_scratchpad,foot-impala,none,foot --app-id=foot-impala -e impala"
          "ALT,b,toggle_named_scratchpad,foot-bluetui,none,foot --app-id=foot-bluetui -e bluetui"
          "ALT,a,toggle_named_scratchpad,foot-wiremix,none,foot --app-id=foot-wiremix -e wiremix"

          "SUPER,1,view,1,0"
          "SUPER,2,view,2,0"
          "SUPER,3,view,3,0"
          "SUPER,4,view,4,0"
          "SUPER,5,view,5,0"
          "SUPER+SHIFT,1,tag,1,0"
          "SUPER+SHIFT,2,tag,2,0"
          "SUPER+SHIFT,3,tag,3,0"
          "SUPER+SHIFT,4,tag,4,0"
          "SUPER+SHIFT,5,tag,5,0"

          "SUPER,h,focusdir,left"
          "SUPER,j,focusdir,down"
          "SUPER,k,focusdir,up"
          "SUPER,l,focusdir,right"
          "SUPER+SHIFT,h,exchange_client,left"
          "SUPER+SHIFT,j,exchange_client,down"
          "SUPER+SHIFT,k,exchange_client,up"
          "SUPER+SHIFT,l,exchange_client,right"
        ];

        mousebind = [
          "SUPER,btn_left,moveresize,curmove"
          "SUPER,btn_right,moveresize,curresize"
        ];
      };
    };
  };
}
