# What the student adds after setup

Give this as a short checklist with their real module folder names. One line per action.

Start the checklist with this line: "You never need to make or convert .md files. Drop in your
files as below and Claude writes the notes."

## For each module (`Modules/<module>/`)

- **`Slides/`**: the lecture slides as PDF files. From PowerPoint: File > Export > Create PDF.
  From Google Slides: File > Download > PDF. Readable PDFs matter: the agents read the actual
  slides, and a module with no slides cannot be used for theory in assignments unless the student
  accepts working from their own notes instead.
- **`Briefs/`**: each assignment's brief, rubric (marking guide) and any extra instructions or
  guidance slides from the lecturer. PDF, Word or pasted text all work. Name them so the
  assignment is clear, for example `A1 brief.pdf`, `A1 rubric.pdf`.
- **`Notes/`**: leave empty. Ask Claude "make study notes for <module> week 3" and the notes land
  here. Any notes the student already has (Markdown or text) can go here too.
- **`Assignment/`**: leave empty. The pipeline saves plans, drafts, checks and final files here, one
  subfolder per assignment.

## Once, for the whole workspace

- **`My Writing/samples/`**: three or more pieces the student wrote themselves (PDF or Word).
  Mark any that had AI help in `My Writing/How to add samples.md`.
- **`Templates/Cover Page Sample.docx`**: only if the university requires a cover page. Use the
  university's own sample.

## After adding notes

Run `pwsh -File .claude/scripts/build-corpus.ps1` (or ask Claude to "rebuild the corpus"). It
lists the terms each module teaches, so drafts use the module's own vocabulary.

## Keeping it healthy

Say "run the health check" any time something seems off. Every line should say OK.
