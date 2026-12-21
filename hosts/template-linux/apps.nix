{
  myConfig.apps = {
    neovim = {
      enable = false;
      languages = {
        nix.enable = false;
        web.enable = false;
        csharp.enable = false;
        java.enable = false;
        sql.enable = false;
        # sql.dialect = "tsql"; # tsql | postgres | mysql | sqlite | ansi
        python.enable = false;
        c.enable = false;
        rust.enable = false;
        tex.enable = false;
      };
    };

    webBrowsers = {
      firefox.enable = false;
      brave.enable = false;
      chromium.enable = false;
    };
  };
}
