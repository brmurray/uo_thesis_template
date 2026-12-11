# PhD Thesis — LaTeX template

An empty LaTeX skeleton for a PhD thesis at the University of Oviedo (Dept. of
Electrical, Electronics, Communications and Systems Engineering): the preamble,
page setup, title pages, front matter and build commands are in place, and
every chapter is a placeholder waiting for content.

## Getting a copy

You need [git](https://git-scm.com/downloads) installed. Open a terminal, go
to the folder where you want your thesis to live, and download ("clone") the
template:

```sh
cd ~/Documents                        # or wherever you keep your work
git clone <REPO_URL> my-thesis        # <REPO_URL>: the link you were given
cd my-thesis                          # all later commands run from here
```

This creates a folder called `my-thesis` (call it whatever you like) with a
full copy of the template inside.

The copy is still connected to the template's history. To make it your own
project, starting fresh, remove that history and start a new one:

```sh
rm -rf .git                           # forget the template's history
git init                              # start your own
git add .
git commit -m "Start thesis from template"
```

From then on, `git add` and `git commit` save snapshots of your own work. If
you want a backup online (GitHub, GitLab, ...), create an empty repository
there and follow the instructions it shows for "push an existing repository".

## Making it yours

Once you have your copy:

1. Fill in title, author, supervisors and date in the four `portada/` files,
   and `\thesistitle` / `\thesisauthorinitials` in `PhD_Thesis.tex` (they
   print under the table of contents).
2. Rename the chapters: edit each `\chapter{...}` and `\label{chap:...}`, and
   the matching comment above `\subfileinclude` in the master. Add or remove
   `chapters/chN/` directories (and their `\subfileinclude` lines) as needed.
3. Replace the example entries in `biblio.bib`, the acronym list and the
   glossary, and `Appendix_Example.tex`.

The master document is `PhD_Thesis.tex`. Chapters are written as
[`subfiles`](https://ctan.org/pkg/subfiles), so each chapter can be compiled on
its own using the master preamble, or compiled together as the full book.

## Repo structure

```
├── PhD_Thesis.tex      master document (preamble + assembly)
├── biblio.bib          shared BibTeX database
├── justfile            build commands
├── chapters/
│   ├── ch1/            Introduction
│   │   ├── Ch1.tex       chapter body (subfiles document)
│   │   ├── Ch1_*.tex     long sections split into their own subfiles (optional)
│   │   └── img/          figures used by this chapter only
│   ├── ch2/            State of the Art
│   ├── ch3/ … ch6/     placeholder chapters
│   └── ch7/            Conclusions
├── portada/            title pages + university crest
├── preliminar/         acknowledgements, resumen, abstract, acronyms, glossary
├── appendix/
│   ├── Appendix_*.tex    appendices (an example + a list of papers)
│   ├── *.pdf             published papers, included verbatim (add your own)
│   └── img/              appendix figures
├── _rendered/          build output (git-ignored)
└── toc.pdf             output of `just extract_toc` (git-ignored)
```

## Building

[`just`](https://github.com/casey/just) is a small command runner: it keeps
a list of named shell scripts ("recipes") in the `justfile` at the repo root,
so instead of typing a long `latexmk ...` command you type `just build`. Run
`just` on its own to see every recipe, and open the `justfile` to see exactly
what each one does. Install it with `brew install just` (macOS) or see its
link above for other systems.

Requires a TeX distribution with `latexmk` (TeX Live) and
[`just`](https://github.com/casey/just). `just extract_toc` additionally needs
`pdfjam`, and the recipes that open a PDF shell out to `code` (VS Code).

**Always build from the repo root.** Every relative path in the sources —
`\graphicspath`, `\include`, `\subfileinclude` — is written relative to the
root, so the working directory must be the root whether you are building the
whole thesis or a single chapter.

```sh
just             # list all recipes
just build       # compile the full thesis -> _rendered/PhD_Thesis.pdf
just render      # build, then open the PDF in the running VS Code window
just watch       # build, open, then rebuild on every save until Ctrl-C
just open        # just open an already-built PDF
just clean       # wipe _rendered/
just all         # clean, then render
```

Every one of those takes an optional **chapter name** (not a path) to act on a
single chapter instead of the whole book. The name is the directory under
`chapters/`, and the recipe globs for the `.tex` inside it:

```sh
just render ch1     # chapters/ch1/Ch1.tex -> _rendered/Ch1.pdf
just clean ch1      # remove only _rendered/Ch1.*
just all ch1        # clean + render that one chapter
```

The same recipes also accept an **appendix name**. If no `chapters/<name>/`
matches, the name is looked up in `appendix/`. The match ignores case and the
`Appendix_` prefix is optional:

```sh
just all appendix_example   # appendix/Appendix_Example.tex -> _rendered/Appendix_Example.pdf
just render example         # same appendix, short form
```

Appendices are plain `\include` fragments (no `\documentclass`), so they cannot
be compiled directly. Instead, the recipe writes a throwaway subfiles wrapper to
`_rendered/_standalone/<Name>.tex`. The wrapper loads the master preamble, calls
`\appendix`, and `\input`s the appendix. That wrapper is the file latexmk
compiles. It is regenerated on every run, so never edit it.

One more recipe, for checking pagination of the front matter:

```sh
just extract_toc    # build, then slice the ToC pages into ./toc.pdf
```

It locates the ToC by reading the `toc:start` / `toc:end` `\zlabel`s that
bracket `\tableofcontents` in the master, so those must stay put.

Two caveats when building one chapter (or appendix) on its own:

- Cross-chapter `\ref`s (e.g. `chap:state_of_art`) take their numbers from
  the `.aux` of the last full build (`\externaldocument` in the master), so
  they are only as fresh as that build, and print `??` if there is none yet.
- A chapter that pulls in a nested subfile by bare name (`Ch4.tex` doing
  `\subfile{Ch4_Topology}`) will not find it. In the full build the path prefix
  comes from `\subfileinclude{chapters/ch4/Ch4}` in the master; standalone
  there is no prefix, and the name is looked up against the root. Put the
  chapter directory on `TEXINPUTS` for those, keeping the root as cwd:

  ```sh
  TEXINPUTS="chapters/ch4:$TEXINPUTS" latexmk -pdf -outdir=_rendered chapters/ch4/Ch4.tex
  ```

  (No chapter is split this way yet, so this is a note for when one is.)

`build` pre-creates the subdirectories `latexmk -outdir` needs for the `.aux`
files of `\include`d documents. It mirrors only the directories that actually
contain a `.tex`, which is why `_rendered/` holds `chapters/`, `appendix/`,
`portada/` and `preliminar/`, plus `_standalone/` once an appendix has been
built on its own.

Directory names are lowercase (`chapters/`, `appendix/`, `portada/`,
`preliminar/`) and every path in the sources matches that spelling exactly, so
the build is portable to case-sensitive filesystems (Linux, Overleaf). Keep it
that way when adding files: `.tex` filenames stay capitalized (`Ch1.tex`), the
directories that hold them do not.

## Conventions

- **Chapter files** start with `\documentclass[PhD_Thesis]{subfiles}` and
  set their own `\graphicspath` right after the `\chapter{...}` line.
- **Figures** live in the owning chapter's `img/` directory and are included
  by bare name, without a path or extension:

  ```latex
  \includegraphics[width=\linewidth]{my_figure}
  ```

  `\graphicspath` is resolved against the compilation working directory, not
  against the file that contains it, so each chapter declares its `img/`
  directory as a path from the repo root:

  ```latex
  \graphicspath{ {chapters/ch1/img/} }
  ```

  This is why builds must start at the root. Note also that `\graphicspath` is
  global rather than scoped to a subfile — whichever chapter set it last stays
  in effect — so every chapter must set its own instead of inheriting.

  Keep vector sources where possible (`.pdf`, or `.eps` — `epstopdf` is
  loaded in the master preamble and converts on the fly).
- **Labels** follow `chap:`, `sec:`, `subsec:` prefixes
  (`\label{chap:colocated_hypp}`, `\label{sec:ancillary_services}`).
- **Acronyms** are declared once in `preliminar/TD_Pre_4_Acronyms.tex`
  with `\newacronym{key}{SHORT}{Long form}`, and are meant
  to be used in the text via `glossaries-extra` commands such as
  `\glsxtrshort{key}`. No chapter cites one yet, so the printed acronym list is
  still driven entirely by the declarations.
- **Bibliography** uses `chapterbib` (`sectionbib` option) with the shared
  `biblio.bib`. Each chapter and appendix file ends with its own bibliography
  block (`\CitationPrefix{\thechapter.}`, `\bibliographystyle{IEEEtran}`,
  `\bibliography{IEEEabrv,biblio}`), so each one typesets its own reference
  list, with the chapter number as citation prefix.
- **Page setup** is B5 text block imposed on A4 paper, two-sided,
  `openright`; all of it lives in the master preamble, so chapters should not
  redefine geometry or load packages.
