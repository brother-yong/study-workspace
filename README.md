# Study Workspace

A study organiser for university students using Claude Code.

## Install

**Claude (recommended)**

1. Open the Claude desktop app ([claude.ai/download](https://claude.ai/download)) and click **Code**.
2. Open an empty folder, for example `Uni Workspace` in Documents, and paste:

   > Install the skill from https://github.com/brother-yong/study-workspace into my personal
   > Claude skills folder, then tell me when it's ready.

3. Restart the app, open the same folder, and say: **set up my study workspace**

**Codex**

Same steps, but in Codex. Paste:

> Install the skill from https://github.com/brother-yong/study-workspace into ~/.codex/skills,
> then tell me when it's ready.

Codex is not tested yet and its checks are weaker (see below).

**By hand:** download `study-workspace.skill` from
[Releases](https://github.com/brother-yong/study-workspace/releases), unzip it, and copy the
`study-workspace` folder into `~/.claude/skills` (or `~/.codex/skills`).

You need a paid Claude plan with Claude Code (Opus if you have it), plus Python 3 and PowerShell 7.
The skill checks for both and walks you through installing them.

## What it does

- Sets up one folder per module (`Slides`, `Notes`, `Briefs`, `Assignment`).
- Makes study notes from your own lecture slides.
- Helps you plan and check your work, with separate agents for planning, fact-checking and a
  final check.
- Asks for your marks and feedback, and learns from them.

**Before helping with any assignment, it reads that brief's AI-use rules and only does what they
allow.** If a brief bans AI help, it limits itself to study support. It never tries to get around
AI detectors.

## After setup

Put lecture slides (PDF) in `Slides/`, briefs and rubrics in `Briefs/`, and 3 or more pieces of
your own writing in `My Writing/samples/`. Then try "make study notes for <module> week 1".

You never need to make or convert .md files. Just drop in PDFs, and Claude writes the notes.
PowerPoint files: save them as PDF first (File > Export > Create PDF).

## Please read

- **You are responsible for following your university's academic integrity rules.** You decide
  what you submit.
- It only reads files you put in the folder. It never asks for your student ID, passwords or
  logins.
- Tested on Windows. Mac is supported but less tested. In Codex the checks may run in the same chat
  that did the work, which makes them weaker than in Claude.
