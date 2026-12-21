# Java through nvim-jdtls (debug/test bundles, refactor maps, per-project JDK),
# configured in runtime/lua/java_setup.lua with the store paths below.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.apps.neovim.languages.java;
  ext = pkgs.vscode-extensions.vscjava;
  jdks = {
    "17" = pkgs.jdk17;
    "21" = pkgs.jdk21;
  }
  // lib.optionalAttrs (pkgs ? jdk25) { "25" = pkgs.jdk25; };
  javaOpts = {
    jdtls = "${pkgs.jdt-language-server}/bin/jdtls";
    lombok = "${pkgs.lombok}/share/java/lombok.jar";
    formatter_url = "${../runtime/eclipse-formatter.xml}";
    bundle_globs = [
      "${ext.vscode-java-debug}/share/vscode/extensions/vscjava.vscode-java-debug/server/com.microsoft.java.debug.plugin-*.jar"
      "${ext.vscode-java-test}/share/vscode/extensions/vscjava.vscode-java-test/server/*.jar"
    ];
    jdks = lib.mapAttrs (_: toString) jdks;
    runtimes = lib.mapAttrsToList (v: p: {
      name = "JavaSE-${v}";
      path = toString p;
      default = v == "21";
    }) jdks;
  };
in
{
  options.myConfig.apps.neovim.languages.java.enable = lib.mkEnableOption "Java support in Neovim";

  config = lib.mkIf (config.myConfig.apps.neovim.enable && cfg.enable) {
    programs.nvf.settings.vim = {
      languages.java = {
        enable = true;
        lsp.enable = false; # nvim-jdtls owns the client
        extensions.gradle-nvim.enable = true;
      };

      extraPlugins.nvim-jdtls.package = pkgs.vimPlugins.nvim-jdtls;
      luaConfigRC.java = inputs.nvf.lib.nvim.dag.entryAnywhere ''
        require("java_setup").setup(vim.json.decode([==[${builtins.toJSON javaOpts}]==]))
      '';

      extraPackages = [
        pkgs.gradle
        pkgs.checkstyle
      ];

      formatter.conform-nvim.setupOpts.formatters_by_ft.java = [
        "organize_java_imports"
        "lsp_format"
      ];

      diagnostics.nvim-lint.linters_by_ft.java = [ "checkstyle" ];
    };
  };
}
