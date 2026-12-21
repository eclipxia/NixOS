{ ... }:
{
  myConfig.apps.editors.neovim = {
    enable = true;
    languages = {
      nix.enable = true;
      web.enable = true;
      csharp.enable = true;
      java.enable = true;
      sql.enable = true;
      python.enable = true;
      c.enable = true;
      rust.enable = true;
      tex.enable = true;
    };
  };
}
