# Modules: Folder Guide

This folder holds your course materials, organised so the agent can tell modules apart.

Step 2 of [[Workflow]].

## Convention

- **One subfolder per module**, named `Modules/<MODULE CODE> - <module name>/`, for example
  "ABC1001 - Example Module". The module list is in `.claude/student-profile.md`.
- Inside each module subfolder:
  - a `<MODULE CODE> Module Expert.md`, copied from `Modules/TEMPLATE/TEMPLATE Module Expert.md`
    and renamed to that module's code (it stays at the module root),
  - `Slides/`: that module's **slides saved as PDF** (the Read tool reads PDF, not PowerPoint; in
    PowerPoint use *File → Export → Create PDF*), plus readings and reading lists,
  - `Notes/`: study notes (`.md`), the `<MODULE CODE> Lecture Notes.md` hub, cheat sheets and
    note-style summaries,
  - `Briefs/`: assignment briefs, rubrics, structured briefs, case files and lecturer assignment
    guidance,
  - `Assignment/`: one subfolder per assignment (for example `A1 - essay proposal`) holding plans, drafts,
    checks, final files and `feedback.md`.

## How the agent uses this

When the student names a module, launch `module-briefer` using the module's instruction sheet.
It inventories relevant readable sources and follows **Source provenance** in
`.claude/pipeline-rules.md`: original decks are preferred; saved notes need explicit brief/student
acceptance, with notes read and unverified originals recorded separately. Missing required sources
otherwise stop the topic. A saved slide reference does not prove the deck exists.

The briefing supports planning and drafting; independent fact-checker and vetter roles may still
open the module folder and original sources. See `.claude/agents/module-briefer.md` for its complete
source-proof and handoff contract. Study notes live in the module's `Notes/` folder; the corpus
scans the module folder (Module Expert, `Notes/`, `Slides/`), skips `Briefs/` and `Assignment/`, and
excludes guide/admin files.

## Excel and Solver

Unless `.claude/student-profile.md` says otherwise, assume the student has no prior Excel
experience. These are the workspace's default layout rules; a standing note in the profile or an
explicit instruction from the student overrides any of them.

- **Outcome only.** A workbook holds the model, its inputs and its results. Headers, units and
  short labels only: no prose cells, no intro sheet, no explanation columns, no "how to read this"
  blocks. A Sources sheet only when the brief requires references. No working-notes `.md` beside
  it.
- **Plain and small.** For a new model, build fresh rather
  than patching a big workbook. If the student designates an existing workbook to edit, that
  instruction and its authoritative path override this fresh-build preference; preserve its content
  and apply only the authorised changes. Aim for three sheets (inputs, model, results) of about 60 rows
  each. Raw evidence lists of hundreds of rows become typed totals with a one-line source note,
  unless the student asks to keep the trail.
- **Plain cells only.** Values and formulas that point at cells. No named cells (defined names),
  no merged cells, no conditional formatting, no charts, no macros, no array formulas, no custom
  number formats. Standard number formats only (0, 0.00, 0%), bold headings, a sensible column
  width. Restrained colour accents to group criteria are fine when asked for. Never tag a label or
  cell "(typed)": it is clutter. Typed inputs need no tag.
- **Only the functions the module's decks teach.** List the functions the module's decks cover
  (for example SUM, SUMPRODUCT, MIN, MAX, COUNT, COUNTIF and VLOOKUP) in the module's Module
  Expert file or read them from the decks. Use no other function unless the student allows it. A
  step that cannot be done with the taught functions is kept out and reported, not solved with an
  untaught one.
- **Reply in chat with the file path and the answer figures.** No walkthrough, no small talk.
- **No frozen panes.** Leave all worksheets unfrozen, with no split panes, unless the student
  explicitly requests them.
- **Compact mixed layout.** Pair related tables
  where they fit without sideways scrolling, with one blank column between them; stack wider
  tables with one blank row between sections. Avoid long empty gaps and arranging everything
  vertically. When colour is requested, use restrained accents rather than default pastel blocks.
- **Borders and alignment.** Thin grey borders (RGB
  128,128,128) on every cell of every table; none on titles, notes or blank gap cells. One
  alignment standard: table titles left, header row centred and wrapped, text cells left, numeric
  cells right, short codes (plate, rank, ref, flags) centred. Widen columns only where text is cut
  off; never show ####.
- **Explanation only on request.** When the student asks to understand or learn it, pitch at
  beginner level unless the profile says otherwise: the ribbon path (*Data → Solver → Set
  Objective*), the formula, the cell it goes in.
- **Build when the student asks, where that activity is permitted.** Follow the exact AI-use
  policy in `CLAUDE.md` and `.claude/pipeline-rules.md`; a build request does not override
  assessment restrictions. If it is unclear whether they want it built or want coaching to build
  it themselves, ask.
- The student's plain two-sentence defence of each model element lives in the approved plan's
  complexity budget (see "Keep it explainable" in `.claude/pipeline-rules.md`), not in the
  workbook.

## Setting up a new module

1. Copy the `TEMPLATE` folder to `Modules/<CODE> - <Module Name>/` (just `<Module Name>` if it
   has no code). It already holds `Slides/`, `Notes/`, `Briefs/` and `Assignment/`, each with a one-line
   `README.md` that can stay.
2. Rename `TEMPLATE Module Expert.md` to `<CODE> Module Expert.md` and change its first heading
   from `TEMPLATE` to the code. It works as-is otherwise; add module-specific notes if you like.
3. Add the module to the module list in `.claude/student-profile.md` and a row to the module
   table in `Workflow.md`, in the same shape as the existing rows.
4. Run the health check. Then tell the student what to drop in: slide PDFs into `Slides/`,
   briefs into `Briefs/`. The pipeline writes plans, drafts and checks into `Assignment/<assignment>/`.
5. Run `pwsh -File .claude/scripts/build-corpus.ps1` after adding, editing or deleting notes.
   It rebuilds module-specific terms and a note-source manifest; terms are screening aids, not source proof.

## Retired modules

Finished modules move to `Modules/_archive/` as whole folders, keeping their inner layout. Nothing there is loaded for current work. The
folder is the record, not an instruction. Never draft from an archived module unless the student
names it. `TEMPLATE` and `_archive` are both skipped by the corpus build.
