{
  lib,
  stdenvNoCC,
}:

stdenvNoCC.mkDerivation {
  pname = "academic-templates";
  version = "1.0.0";

  preHook = ''
    out=''${tex-}
  '';

  src = ./.;

  outputs = [ "tex" ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$tex/tex/lualatex"
    cp -r src "$tex/tex/lualatex/src"
    cp main.sty "$tex/tex/lualatex/academic-templates.sty"
    runHook postInstall
  '';

  passthru.tlDeps =
    ps: with ps; [
      beamertheme-metropolis
      changepage
      chngcntr
      etoolbox
      fancyhdr
      float
      fontspec
      geometry
      hyperref
      lipsum
      lm
      luacode
      lualatex-math
      microtype
      newunicodechar
      pgf
      pgfopts
      ragged2e
      selnolig
      setspace
      tocloft
    ];

  meta = with lib; {
    description = "ABNT-compliant LaTeX templates for academic documents";
    longDescription = ''
      A collection of LaTeX packages providing ABNT-compliant formatting,
      shared commands, and thesis-specific macros for academic documents
      in Brazilian Portuguese, designed for Pandoc and LuaLaTeX.
    '';
    license = licenses.lppl13c;
    platforms = platforms.all;
  };
}
