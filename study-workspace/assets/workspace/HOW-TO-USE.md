# How to Use This Workspace

This is the student guide. [Workflow.md](Workflow.md) maps the files, and [CLAUDE.md](CLAUDE.md)
and [.claude/pipeline-rules.md](.claude/pipeline-rules.md) hold the rules. Your details (name,
university, course, referencing style, modules) are in `.claude/student-profile.md`.

## Your modules

Setup has already created one folder per module under `Modules/`, each with `Slides/`, `Notes/`,
`Briefs/` and `Work/` and a Module Expert file. To add a module later, say "set up a new module"
and give its code and name. Or do it by hand:

1. Copy `Modules/TEMPLATE/` into a folder named for the module and rename its Module Expert file
   to `<CODE> Module Expert.md`.
2. Add the module to `.claude/student-profile.md` and a row to the module table in
   [Workflow.md](Workflow.md).
3. Fill the folders as below.

What goes in each folder:

- `Slides/`: lecture decks saved as readable PDFs, plus readings. In PowerPoint use
  *File > Export > Create PDF*.
- `Notes/`: your revision notes (`.md`). After adding, editing or deleting notes, rebuild the
  taught-term lists with `pwsh -File .claude/scripts/build-corpus.ps1`.
- `Briefs/`: each assignment brief, case, rubric and any lecturer instructions for it.
- `Work/`: one folder per assignment. The pipeline saves its plans, drafts and checks here.

Saved notes can be used for an assignment when its brief or you explicitly accept that route.
The handoff says which notes were read and which original sources were not checked.
A missing required deck stops work until it is supplied or an allowed notes route is accepted.

## Each assignment

By default the pipeline runs lean: one final check on the finished file and no hash or handoff
files. Ask for the full audit trail if you want it.

1. Save the brief, case, rubric and lecturer instructions in the module's `Briefs/` folder. The
   pipeline saves its plans, drafts and checks in `Work/<assignment>/` of the same module.
2. Name the assignment and the file to work on, including whether it is your writing or an
   AI-assisted draft. The brief's exact AI-use policy decides what help is permitted.
3. Review the saved plan at **STOP 1** and approve it before drafting.
4. Read the content-vetting findings at **STOP 2**, including the verified count, source links
   and unresolved markers. A content pass covers the saved draft; it does not verify an export.
5. Resolve markers or explicitly accept the recorded outstanding limitations. Approve the content
   so a final snapshot can be saved.
6. Export in the brief's required format, apply layout, then verify the actual final file.
   A delivery pass follows that final check.
7. If you retype into your university's submission system, copy the finished text back into
   `Modules/<module>/Work/<assignment folder>/<name>-typed.md`. It is compared with the exact approved final snapshot
   path recorded in `<name>-handoff.md`.

The handoff records the designated authoritative source, approved plan and mode, count basis,
marker decisions, final snapshot/export paths and verification. Choose the recorded deliverable
instead of assuming every file in `Work/` is ready to submit.

When you get a mark or feedback, tell the workspace. It records what the feedback teaches so later
work improves.

## References, visuals and formats

Citations follow the brief, else your default style in `.claude/student-profile.md`, under the
[citation rules](.claude/citation-rules.md). If you have your university's style guide, save it in
`Templates/` so the roles read it. A group section uses its
[references-to-merge handover](Templates/group-section.md); a presentation uses
its [spoken attribution mode](Templates/presentation-script.md).

Fill visual placeholders using their exact actions, then record their resolution under the shared
marker rules. Do not delete unresolved placeholders simply to make an export look finished.
Word-count inclusions and tolerance come from the saved brief-specific count contract.
Use the required submission format and cover sheet; Aptos is a Word setting, not a Markdown font.

For small edits, the root routing rules determine the checks. For a whole-draft review, ask
explicitly; it does not run automatically. For your own prose, findings help you revise within
the assignment's AI policy.

## Your writing voice

Put at least three samples of your own writing in `My Writing/samples/`. See
[How to add samples](My%20Writing/How%20to%20add%20samples.md). The workspace builds a voice
profile from them and uses it when drafting where AI drafting is permitted.

## Keeping it working

- **Pick Opus for the chat.** The chat model plans and judges, so it should be Opus. The roles it
  launches pick their own model (Opus to plan, check and lay out, Sonnet to write and edit), so you
  never set those. The table is under "Roles and models" in [CLAUDE.md](CLAUDE.md).
- **Health check.** Say "run the health check", or run
  `pwsh -File .claude/scripts/check-workspace.ps1` yourself. It only reads. Every line should say
  OK. A FAIL line says in plain words what is wrong.
- **Semester end.** Once all results are in, say "archive the semester". Finished modules move to
  `Modules/_archive/`.
- **New module.** Say "set up a new module" and give its code and name.

## Where things are

| Location | Contents |
|---|---|
| `.claude/student-profile.md` | Your name, university, course, referencing style, Python command and module list |
| `Tracker.md` | Assessment status, updated only from your confirmation |
| `Modules/<module>/` | One folder per module, holding its Module Expert file and four subfolders |
| `Modules/<module>/Slides/` | Lecture decks (PDF), readings and reading lists |
| `Modules/<module>/Notes/` | Revision notes, the lecture notes hub and cheat sheets |
| `Modules/<module>/Briefs/` | Briefs, cases, rubrics, structured requirements and lecturer assignment guidance |
| `Modules/<module>/Work/` | One folder per assignment: plans, drafts, source proof, findings, handoffs and deliverables |
| `Modules/TEMPLATE/`, `Modules/_archive/` | The blank module to copy, and finished modules |
| `My Writing/` | Your writing samples, the measured voice profile (once built) and your edit lessons |
| `Templates/` | Brief Reader, Note Maker, and the presentation and group-section modes |
| `.claude/agents/` | Role instruction files |
| `.claude/scripts/` | Mechanical checks, corpus and export helpers |
