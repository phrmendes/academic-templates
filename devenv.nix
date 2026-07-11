{ pkgs, ... }:

let
  academic-templates = pkgs.callPackage ./package/package.nix { };
  tex = pkgs.texliveSmall.withPackages (ps: [
    academic-templates
  ]);
in
{

  name = "academic-templates";

  packages =
    with pkgs;
    [
      pandoc
      tex
      liberation_ttf
    ]
    ++ (with pkgs.luaPackages; [
      busted
      dkjson
    ]);

  enterShell = ''
    export LUA_PATH="$LUA_PATH;$PWD/package/src/?.lua"
  '';

  tasks = {
    "tmpl:test".exec = "busted tests/ --pattern test_";
    "tmpl:article".exec = "cd templates/article && pandoc --defaults pandoc.yaml main.md";
    "tmpl:slides".exec = "cd templates/slides && pandoc --defaults pandoc.yaml main.md";
    "tmpl:thesis".exec = "cd templates/thesis && pandoc --defaults pandoc.yaml main.md";
    "tmpl:all".exec = "echo done";
    "tmpl:all".after = [
      "tmpl:article"
      "tmpl:thesis"
      "tmpl:slides"
    ];
  };
}
