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
    mkdir -p "$tex/tex/lualatex/AcademicTemplates"
    cp *.sty "$tex/tex/lualatex/AcademicTemplates/"
    cp *.lua "$tex/tex/lualatex/AcademicTemplates/"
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
      luacode
      lualatex-math
      microtype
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
