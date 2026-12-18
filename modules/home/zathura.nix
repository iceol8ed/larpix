{
  flake.modules.homeManager.zathura = { pkgs, ... }: {
    programs.zathura = {
      enable = true;
      package = pkgs.zathuraPkgs.zathuraWrapper.override {
        plugins = [ pkgs.zathuraPkgs.zathura_pdf_mupdf ];
      };
    };
    xdg.mimeApps.enable = true;
    xdg.mimeApps.defaultApplications = {
      "application/pdf" = [ "org.pwmt.zathura.desktop" ];
      "application/x-pdf" = [ "org.pwmt.zathura.desktop" ];
    };
  };
}
