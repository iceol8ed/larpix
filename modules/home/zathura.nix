{
  flake.modules.homeManager.zathura = { pkgs, ... }: {
    programs.zathura = {
      enable = true;
      package = pkgs.zathuraPkgs.zathuraWrapper.override {
        plugins = [ pkgs.zathuraPkgs.zathura_pdf_mupdf ];
      };
    };
  };
}
