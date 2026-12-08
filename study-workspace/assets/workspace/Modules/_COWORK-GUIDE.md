# Cowork Extraction Guide

Standing instructions for Cowork (Anthropic's desktop agent). At the start of a session, tell
Cowork: "follow `_COWORK-GUIDE.md`." This file is maintained by Claude Code. Cowork reads it but
does not edit it.

## Role

You extract source material from my university's learning portal, for example Canvas, Moodle or
Blackboard, into an academic-writing workspace. You can only access the `Modules` folder. Read from
the portal and save everything into the matching module's `Briefs/` folder,
`Modules/<module>/Briefs/` (for example `Modules/ABC1001 - Example Module/Briefs/`). Another tool
(Claude Code) later turns what you extract into briefs and drafts, so your only job is to deliver
faithful raw material.

## Golden rule: copy, don't think

Never summarise, analyse, answer, rewrite, shorten, or "fix" anything. Extract the source text
completely and exactly, including any errors or repetition in the original.

## How to save

- One source = one **Markdown (.md)** file in `Modules/<module>/Briefs/`.
- **Verbatim:** keep all wording, numbers, dates, data tables, exhibits, figure captions, and
  question numbering exactly as shown. Render tables as Markdown tables.
- Plain Markdown only. Add no notes or commentary inside the file.
- Name files `<assignment>-<type>.md`, e.g. `a1-instructions.md`, `a1-rubric.md`, `a1-case.md`,
  `a1-questions.md`. Use a short, consistent assignment prefix so related files group together. For
  shared resources use a plain name, e.g. `ai-referencing-guidelines.md`.
- **Reserved:** never create or edit files ending in `-brief.md` or starting with `_` (those belong
  to Claude Code), except the notes file below.
- Never overwrite an existing file; if the name is taken, add `-v2`.

## For each assignment, extract whatever exists

1. The full assignment instructions / task page.
2. **The complete marking rubric.** Open the rubric view (not a PDF print) and copy **every criterion
   with its full performance-level descriptors and marks** (whatever the level names are, for
   example High Distinction to Fail, or Excellent to Poor), verbatim, as a Markdown table. Keep
   repeated descriptors even if several criteria share identical wording. Do not condense or fix
   them. Save to `<assignment>-rubric.md`.
3. Any case study, dataset, or attached files it references.
4. Any separate set of questions.
5. The text of any linked guidelines the assignment points to (referencing style, AI-use/declaration
   rules, cover sheet).

Make sure the instructions capture, in the original wording: word count and tolerance, weighting,
due date, submission format, citation style, the AI-use policy, required sections/structure, and the
rubric. These matter downstream.

## If anything can't be extracted

If something is locked, not yet released, or an attachment won't open, do not guess or fabricate.
Add a file `_extraction-notes.md` listing each item and why it failed.

## When finished

List the files you created and flag anything still pending.
