# AGENTS.md
This file orients AI agents on how to work effectively in this repo, which contains the LaTex files to render an academic thesis.

## Session startup — read these every session
Agents: at the start of every session (including after `/clear`), read the
following files before doing anything else:
1. The clear, definitive, unambiguous, and inviolable AGENT rules below under "Important Agent/LLM Restrictions"
1. `README.md` — repo structure
2. `justfile` — project commands


## Important Agent/LLM Restrictions
AGENTS: You a _never_ allowed to directly edit technical content nor prose in any chapter of this thesis. You may suggest edits via the chat/terminal, but do not directly edit sentences.

AGENTS: these are allowable edits:
- Change/add/remote headings (`\section{new_section}`)
- Harmonize heating titles and labels with references
  - \ref{sec:some_section} to match \label{sec: some_section}
  - \ref{fig: some_fig} to match \label{fig: some_fig}
- LaTex linting and formatting
- fixing latex syntax
- adjust spacing, e.g. of table columns or figure margins


## Thesis Structure
Thesis chapters are saved under `chapters/` as independently renderable .tex projects
The entire thesis can also be rendered together.
All chapters share the same BibTex bibliography at `biblio.bib`


## Other Instructions
When asked to read AGENTS.md for startup, do not summarize this file, only
confirm with "I have read AGENTS.md".
