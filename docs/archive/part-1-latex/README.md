# Four-Channel PWM Controller - Project Management section (IEEE, BO style)

| File | Content |
|---|---|
| `main.tex` | Document text (sections, tables, references) |
| `preamble.tex` | Page layout, colours, fonts, headings, callout boxes, header/footer |
| `fig1.tex` | Fig. 1 - detailed architecture of the four-channel PWM controller (TikZ) |
| `fig2.tex` | Fig. 2 - complete project flow, owners, tools, outputs (TikZ) |
| `PWM_Project_Management.pdf` | Compiled result |

## Build
Needs a TeX Live install (pdflatex, latexmk) with: extsizes, lmodern, microtype, titlesec, fancyhdr,
tikz/pgf, tcolorbox, enumitem, caption, booktabs, tabularx, colortbl, hyperref.

    make          # or: latexmk -pdf main.tex

Compile twice (latexmk does it) so the first-page side tab and cross-references are correct.
`fig1.tex` and `fig2.tex` are included by `main.tex` with `\input`; keep them in the same folder.

## Overleaf
Upload the zip. The main document is `main.tex` (it holds `\documentclass`). If Overleaf ever compiles another file, use Menu > Main document > `main.tex`. Compiler: pdfLaTeX.
