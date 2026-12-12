# Academic templates

ABNT-compliant academic templates for articles, theses, and slides — LuaLaTeX + Pandoc + Nix.

## Quick start

```bash
devenv shell
devenv tasks run tmpl:article  # build article
devenv tasks run tmpl:thesis   # build thesis
devenv tasks run tmpl:slides   # build slides
devenv tasks run tmpl:all      # build all three
devenv tasks run tmpl:test     # run busted tests
```

## Templates

| Template | Output                          | Package                                   |
| -------- | ------------------------------- | ----------------------------------------- |
| Article  | `templates/article/article.pdf` | `\usepackage{academic-templates}`         |
| Thesis   | `templates/thesis/thesis.pdf`   | `\usepackage[thesis]{academic-templates}` |
| Slides   | `templates/slides/slides.pdf`   | `\usepackage{academic-templates}`         |

## Package structure

```
package/
├── main.sty              ← entry point
├── src/
│   ├── packages.sty      ← shared \usepackage declarations
│   ├── commands.sty      ← \insertFigure, \insertTable
│   ├── fmt.sty           ← ABNT formatting, fonts, captions
│   ├── thesis.sty        ← thesis TeX macros
│   └── thesis.lua        ← thesis Lua logic
└── package.nix           ← nixpkgs texlive derivation
```

## Using as a dependency

```nix
# flake.nix
inputs.academic-templates.url = "github:phrmendes/academic-templates";

# In your derivation
texliveSmall.withPackages (ps: [ academic-templates ]);
```

## Tests

```bash
devenv tasks run tmpl:test   # run the Lua and LaTeX tests
```

## License

Apache-2.0 — Copyright © 2024 Pedro Mendes
