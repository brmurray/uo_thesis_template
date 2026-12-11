main := "PhD_Thesis"

# List available recipes
default:
    @just --list

# Resolve a name to the .tex file to compile; empty -> the whole thesis.
#   ch1                   -> chapters/ch1/Ch1.tex
#   Appendix_Example (or Example; case-insensitive)
#                         -> a generated subfiles wrapper around appendix/Appendix_Example.tex
# Appendices are plain \include fragments (no \documentclass), so to build one
# standalone we wrap it in a throwaway subfiles document under _rendered/_standalone/.
_resolve chapter="":
    #!/usr/bin/env bash
    set -euo pipefail
    if [ -z "{{chapter}}" ]; then
        echo "{{main}}.tex"
        exit 0
    fi
    shopt -s nocaseglob nullglob
    files=(chapters/{{chapter}}/*.tex)
    if [ ${#files[@]} -gt 0 ]; then
        echo "${files[0]}"
        exit 0
    fi
    files=(appendix/{{chapter}}.te[x] appendix/Appendix_{{chapter}}.te[x])  # [x] forces globbing so nocaseglob applies
    if [ ${#files[@]} -gt 0 ]; then
        src="${files[0]}"
        name="$(basename "${src%.tex}")"
        wrapper="_rendered/_standalone/$name.tex"
        mkdir -p _rendered/_standalone
        printf '%s\n' \
            '\documentclass[{{main}}]{subfiles}' \
            '\begin{document}' \
            '\appendix' \
            "\\input{appendix/$name}" \
            '\end{document}' > "$wrapper"
        echo "$wrapper"
        exit 0
    fi
    echo "error: no .tex file found in chapters/{{chapter}}/ or appendix/ for '{{chapter}}'" >&2
    exit 1

# Remove build artefacts: everything, or just those of one chapter
clean chapter="":
    #!/usr/bin/env bash
    set -euo pipefail
    if [ -z "{{chapter}}" ]; then
        rm -rf _rendered/*
    else
        target="$(just _resolve {{chapter}})"
        rm -f "_rendered/$(basename "${target%.tex}")".*
    fi

# Compile the thesis (or one chapter) without opening anything
build chapter="":
    #!/usr/bin/env bash
    set -euo pipefail
    target="$(just _resolve {{chapter}})"
    find . -name '*.tex' -not -path './_rendered/*' -not -path './.git/*' -exec dirname {} \; | sort -u | xargs -I{} mkdir -p "_rendered/{}"
    latexmk -pdf -outdir=_rendered "$target"

# Build the thesis (or one chapter) and open the PDF in VS Code
render chapter="": (build chapter) (open chapter)

# Watch and rebuild on every save: `just watch ch2` refreshes _rendered/Ch2.pdf
# whenever Ch2.tex (or anything it \inputs) changes.  Opens the PDF once, then
# keeps running until you hit Ctrl-C.
watch chapter="": (build chapter) (open chapter)
    #!/usr/bin/env bash
    set -euo pipefail
    target="$(just _resolve {{chapter}})"
    # -pvc  = "preview continuously": poll the sources and recompile on change.
    # -view=none  because the PDF is already open in the editor.
    # nonstopmode  so a LaTeX error doesn't halt the watch loop waiting on stdin.
    latexmk -pdf -outdir=_rendered -pvc -view=none -interaction=nonstopmode "$target"

# Open an already-rendered PDF in the existing VS Code window
open chapter="":
    #!/usr/bin/env bash
    set -euo pipefail
    target="$(just _resolve {{chapter}})"
    code -r "_rendered/$(basename "${target%.tex}").pdf"

# Clean rebuild: `just all` for the thesis, `just all ch1` for one chapter
all chapter="": (clean chapter) (render chapter)

# Slice the table-of-contents pages out of the thesis into ./toc.pdf
extract_toc: (build "")
    #!/usr/bin/env bash
    set -euo pipefail
    aux="_rendered/{{main}}.aux"
    first=$(sed -n 's/.*zref@newlabel{toc:start}.*abspage{\([0-9]*\)}.*/\1/p' "$aux")
    last=$(sed -n 's/.*zref@newlabel{toc:end}.*abspage{\([0-9]*\)}.*/\1/p' "$aux")
    if [ -z "$first" ] || [ -z "$last" ]; then
        echo "error: no toc:start/toc:end markers in $aux -- are the \\zlabel's still around \\tableofcontents in {{main}}.tex?" >&2
        exit 1
    fi
    pdfjam --quiet --fitpaper true --outfile toc.pdf "_rendered/{{main}}.pdf" "$first-$last"
    echo "toc.pdf <- pages $first-$last of {{main}}.pdf"
    code -r toc.pdf
