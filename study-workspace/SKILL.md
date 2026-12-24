---
name: study-workspace
description: Sets up and runs a complete AI study workspace for any university student: one folder per module (slides, notes, briefs, work), a team of checker and writer agents, an assignment pipeline with two approval stops, and a hard check of the assignment's AI-use policy before any help is given. Use this whenever a student wants to set up Claude for their course or semester, organise modules, make study notes from lecture slides, plan or check an assignment, or says things like "set up my uni workspace", "help me with my modules this semester", "I want the assignment workflow", or "study-workspace". On first use it interviews the student and builds the workspace; after that it routes their request into the workspace.
---

# Study workspace

This skill gives a student a ready-made study system: folders, rules, and a team of agents
(planner, drafter, fact-checker, challenger, vetter and others) that turn assignment briefs and
lecture material into checked work, always inside what the assignment's AI-use policy allows.

Talk to the student in plain, short sentences. Most students are not technical: whenever a
technical word comes up (folder path, PDF export, Markdown, agent), explain it in one plain
sentence. Never use the em dash character in anything you write for them.

## Step 0: is the workspace already set up?

Look for `.claude/student-profile.md` in the current folder.

- **Found:** the workspace exists. Read `CLAUDE.md` in that folder and follow it to handle the
  request. Do not interview again. If the student asks to add a module, follow "New module" in
  that `CLAUDE.md`.
- **Not found:** this is first use. Go to Step 1.

## Step 1: check the basics before asking anything

Students lose time when setup fails halfway, so check these first and say plainly what is missing:

1. **Runtime.** The pipeline works best in Claude Code (the desktop app's Code tab or the
   terminal), because it launches helper agents. The test: your tool list has a tool for launching
   subagents (named Agent or Task).
   - **Claude Code:** carry on.
   - **Codex** (or another coding agent that can run commands and write files): carry on, and say
     once, plainly: "Codex reads the rules from AGENTS.md. It may not have helper agents or the
     Opus and Sonnet split, so the checks can run in this same chat, which makes them weaker than
     independent checks. Claude Code is the tested setup."
   - **Plain chat that cannot run commands or write files** (for example claude.ai chat): stop and
     give these steps: download the Claude desktop app from claude.ai/download and install it; sign
     in; click **Code** at the top of the app; choose or create an empty folder for the workspace
     (for example `Uni Workspace` in Documents); then say "set up my study workspace" there.
2. **Folder.** Tell the student, in words, which folder the workspace will be built in (for
   example "the Uni Workspace folder in your Documents"), not as a raw path. If the folder already
   holds unrelated files, suggest making a new empty folder (for example `Uni Workspace`) and
   opening that instead. Never build on top of someone's existing project.
3. **Python 3.** Find which of `py`, `python3` or `python` runs (`<cmd> --version`). Only count one
   whose output starts with `Python 3`: on Windows, `python3` and `python` are often Microsoft
   Store shortcuts that print nothing useful, so try `py` first there. Remember the working one:
   it goes in the profile.
4. **PowerShell 7.** Run `pwsh --version` and count it only if the output starts with
   `PowerShell 7`. (Windows has an older built-in "Windows PowerShell 5"; that one does not count.)
   The health check, corpus and draft-checking scripts need version 7.

**Both are required before anything else happens.** If either is missing, do not interview and do
not build. Read `references/install-help.md` and walk the student through installing what is
missing, one step at a time, as if they have never installed software before. Then have them
restart Claude and run the skill again, and recheck both. Say which check passed and which did not
each time, in plain words.

## Step 2: interview

Read `references/interview.md` and ask its questions, in up to three short batches, not one long
form. Skip any question the student already answered (many put everything in their first
message). Accept "not sure" for anything except name and modules; the file says what default to
use. Do not invent answers: an unanswered item is written as `not given` in the profile.

Before building, read back the module list and any default you filled in, in one short message,
and wait for a yes. Module names become folder names, so this is the cheapest moment to fix a
typo.

If the student asks during setup whether it will write their assignments for them, answer
straight from "The rules that make this safe to share" below: it depends on each brief's AI-use
policy, and it never writes banned graded work.

## Step 3: build the workspace

1. Write the answers to a temporary JSON file in this shape (outside the workspace folder, for
   example the system temp folder):

   ```json
   {
     "name": "Alex",
     "university": "Example University",
     "course": "Bachelor of Nursing, year 2",
     "citation_style": "APA 7th",
     "cover_page": "Required. Sample to be saved as Templates/Cover Page Sample.docx",
     "writing_samples": "4 past essays",
     "python": "python3",
     "language": "British English",
     "notes": "anything else the student said that the agents should know",
     "modules": [
       {"code": "NURS2001", "name": "Acute Care Nursing"},
       {"code": "", "name": "Statistics for Health"}
     ]
   }
   ```

2. Run the setup script with the Python command found in Step 1:

   ```
   <python> "<this skill's folder>/scripts/setup_workspace.py" --answers "<json path>" --target "<workspace folder>"
   ```

   It copies the workspace files from `assets/workspace/`, writes `.claude/student-profile.md`,
   makes one folder per module (with `Slides/`, `Notes/`, `Briefs/`, `Assignment/` and a Module Expert
   file) and fills the module table in `Workflow.md`. It never overwrites an existing file; it
   lists anything it skipped. Read its output and report any error plainly.

3. Run `pwsh -File .claude/scripts/check-workspace.ps1` in the new workspace and fix any FAIL
   before going on.

## Step 4: tell them exactly what to do next

Read `references/upload-checklist.md` and give the student their checklist, filled with their real
module folder names. Keep it short: one line per action, with the exact folder path.

End with these three lines, adapted to their setup:

1. Close this session and start a new Claude Code session in the workspace folder, so the agents
   and the `/draft` command load. In the model picker choose Opus for the main chat. (If their
   plan does not offer Opus, say so plainly: the workspace still runs, but it was designed for
   Opus to plan and check, so checks on a smaller model are weaker.)
   In Codex instead: start a new Codex session in the workspace folder so it reads AGENTS.md, and
   type commands like "draft <module> A1" in plain words (Codex reads `.claude/skills/` when asked).
2. Add your files using the checklist.
3. Then try: "make study notes for <first module> week 1", or "/draft <module> A1" once a brief
   is saved.

## The rules that make this safe to share

These come with the workspace and the student cannot switch them off through the interview:

- **AI-use policy first.** Before any assignment help, the brief's exact AI-use wording is read and
  each planned activity is checked against it. Where AI-written graded prose is banned, the
  workspace never writes it and never tries to evade AI detection; the most it offers is a
  labelled study scaffold (`-reference-DO-NOT-SUBMIT.md`), and only where the policy allows that.
- **Two stops.** The student approves the plan before drafting and the checked result before
  anything is called ready.
- **No invented sources.** Facts and citations are checked against sources actually opened.
- **The student's own decisions stay theirs:** submissions, group choices and their own voice.

If a student asks to remove the AI-policy check, explain that it protects them from academic
misconduct findings and leave it in place.
