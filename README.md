# Study Workspace for Claude

A ready-made study system for university students, set up by Claude Code in about 10 minutes.

It gives you:

- **One folder per module**, each with `Slides/`, `Notes/`, `Briefs/` and `Work/`.
- **A team of helper agents**: a planner, a drafter, a fact-checker, a challenger that hunts weak
  arguments, a final checker and more. Thinking and checking run on Claude Opus; writing runs on
  Claude Sonnet.
- **An assignment pipeline with two stops**: you approve the plan before anything is written, and
  you approve the checked result before anything is called ready.
- **Study notes** made from your own lecture slides.
- **An AI-policy check that cannot be switched off.** Before helping with any assignment, it reads
  the exact AI-use rules in your brief and only does what they allow. If your brief bans
  AI-written work, it will not write it for you, and it never tries to get around AI detectors.

It works for any course at any university. The first time you run it, it asks about your course,
modules and referencing style, then builds everything around your answers.

## What you need

- A paid Claude plan that includes **Claude Code**, ideally with **Opus** available.
- The **Claude desktop app** (download it from [claude.ai/download](https://claude.ai/download)),
  or Claude Code in a terminal.
- **Python 3** and **PowerShell 7**. Both are free. If you do not have them, the skill notices
  and walks you through installing them step by step, on Windows or Mac.

## Install (the easy way)

1. Open the Claude desktop app and click **Code** at the top.
2. Choose or make an empty folder for your uni work, for example `Uni Workspace` in Documents.
3. Paste this message:

   > Install the skill from https://github.com/brother-yong/study-workspace into my personal
   > Claude skills folder, then tell me when it's ready.

4. When it says it's done, close the Claude app fully and open it again.
5. In your empty folder, say: **set up my study workspace**

## Install (by hand)

1. Click the green **Code** button on this page, then **Download ZIP**, and unzip it.
2. Inside you will find a folder called `study-workspace`. Copy that folder into your Claude
   skills folder:
   - **Windows:** open File Explorer, click the address bar, type `%USERPROFILE%\.claude\skills`
     and press Enter. (If it says the folder does not exist, make a folder called `skills`
     inside `%USERPROFILE%\.claude`.)
   - **Mac:** open Finder, click **Go** in the top menu, then **Go to Folder**, type
     `~/.claude/skills` and press Enter. (Make the `skills` folder if it is missing.)
3. Close the Claude app fully, open it again, open an empty folder in the **Code** tab, and say:
   **set up my study workspace**

You can also download `study-workspace.skill` from the
[Releases](https://github.com/brother-yong/study-workspace/releases) page.

## After setup

Claude gives you a short checklist. In short:

| Put this | In this folder |
|---|---|
| Lecture slides, as PDF | `Modules/<your module>/Slides/` |
| Assignment brief, rubric, lecturer guidance | `Modules/<your module>/Briefs/` |
| 3 or more pieces of your own past writing | `My Writing/samples/` |
| Your uni's cover page sample (if needed) | `Templates/Cover Page Sample.docx` |

Then try:

- "make study notes for <module> week 1"
- "/draft <module> A1" once a brief is saved
- "run the health check" if anything seems off

It also asks for your marks and lecturer feedback after each assignment, and turns them into
lessons so the next assignment avoids the same problems.

## Using Codex instead

The workspace also runs in OpenAI's Codex, which reads the rules from an `AGENTS.md` file the
setup creates.

1. Copy the `study-workspace` folder into your Codex skills folder: `%USERPROFILE%\.codex\skills`
   on Windows, `~/.codex/skills` on Mac (make the `skills` folder if it is missing).
2. Restart Codex, open an empty folder, and say: **set up my study workspace**

The catches: Codex may not have helper agents, so the checks can run in the same chat that wrote
the work, which makes them weaker. The Opus and Sonnet split does not apply. Claude Code is the
tested setup; Codex is not tested yet.

## Please read

- **You are responsible for following your university's rules.** This tool checks each brief's
  AI policy, but you decide what you submit. If your brief bans AI help, use it only for what the
  brief allows, such as making study notes from your slides.
- It only reads files you put in the folder. It never asks for your student ID, passwords or
  logins.
- Tested on Windows. Mac support is written in but has had less testing.
