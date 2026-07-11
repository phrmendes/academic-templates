{ pkgs, ... }:

let
  academic-templates = pkgs.callPackage ./package/package.nix { };
  tex = pkgs.texliveSmall.withPackages (ps: [
    academic-templates
  ]);
in
{

  name = "academic-templates";

  packages = with pkgs; [
    pandoc
    tex
    liberation_ttf
  ];

  scripts = {
    article.exec = ''
      cd article && pandoc --defaults pandoc.yaml main.md
    '';
    thesis.exec = ''
      cd thesis && pandoc --defaults pandoc.yaml main.md
    '';
    slides.exec = ''
      cd slides && pandoc --defaults pandoc.yaml main.md
    '';
    all.exec = ''
      cd article && pandoc --defaults pandoc.yaml main.md
      cd ../thesis && pandoc --defaults pandoc.yaml main.md
      cd ../slides && pandoc --defaults pandoc.yaml main.md
    '';
    clean.exec = ''
      rm -f article/article.pdf thesis/thesis.pdf slides/slides.pdf
    '';
  };
}
