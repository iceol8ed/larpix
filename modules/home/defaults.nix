{
  flake.modules.homeManager.defaultApps = { pkgs, ... }: {
    xdg.desktopEntries.helix-foot = {
      name = "Helix";
      exec = "${pkgs.foot}/bin/foot -e ${pkgs.helix}/bin/hx %F";
      terminal = false;
      mimeType = [ "text/plain" ];
    };

    xdg.mimeApps = {
      enable = true;
      defaultApplications = {
        "application/pdf" = [ "org.pwmt.zathura.desktop" ];
        "application/x-pdf" = [ "org.pwmt.zathura.desktop" ];

        "text/html" = [ "helium.desktop" ];
        "application/xhtml+xml" = [ "helium.desktop" ];
        "x-scheme-handler/http" = [ "helium.desktop" ];
        "x-scheme-handler/https" = [ "helium.desktop" ];

        "video/mp4" = [ "mpv.desktop" ];
        "video/x-matroska" = [ "mpv.desktop" ];
        "video/webm" = [ "mpv.desktop" ];
        "video/quicktime" = [ "mpv.desktop" ];
        "video/x-msvideo" = [ "mpv.desktop" ];
        "video/x-flv" = [ "mpv.desktop" ];
        "video/mpeg" = [ "mpv.desktop" ];
        "video/x-ms-wmv" = [ "mpv.desktop" ];

        "text/plain" = [ "helix-foot.desktop" ];
        "text/markdown" = [ "helix-foot.desktop" ];
        "text/x-typst" = [ "helix-foot.desktop" ];
        "text/x-nix" = [ "helix-foot.desktop" ];
        "text/x-python" = [ "helix-foot.desktop" ];
        "text/x-rust" = [ "helix-foot.desktop" ];
        "text/x-c" = [ "helix-foot.desktop" ];
        "text/x-c++" = [ "helix-foot.desktop" ];
        "text/x-go" = [ "helix-foot.desktop" ];
        "text/x-shellscript" = [ "helix-foot.desktop" ];
        "application/x-shellscript" = [ "helix-foot.desktop" ];
        "application/json" = [ "helix-foot.desktop" ];
        "application/xml" = [ "helix-foot.desktop" ];
        "application/x-yaml" = [ "helix-foot.desktop" ];
        "application/toml" = [ "helix-foot.desktop" ];
      };
    };
  };
}
