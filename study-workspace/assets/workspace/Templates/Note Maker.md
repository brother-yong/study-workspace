# Note Maker: study notes from module material

Read this when turning module material into revision notes. The root rulebook and
`.claude/pipeline-rules.md` govern evidence and authority. These notes are study material,
not a submission or a substitute for checking an original source.

## Where notes live

Save new notes in `Modules/<full module folder>/Notes/<lecture number> - <lecture title>.md`,
using the module's folder name under `Modules/`. Do not duplicate or relocate existing notes
merely to match a new naming convention. The corpus builder scans the module folder (its Module
Expert, `Notes/` and `Slides/`) and skips `Briefs/` and `Assignment/`.

Use `[[wiki links]]` for related notes (Obsidian follows them; in any other editor they are plain text). A missing note/image link is a gap, not content
you have read.

## Source provenance

Open the relevant readable source before writing. If the student gives a PowerPoint file
(`.pptx`) that cannot be read, tell them in one plain line how to save it as a PDF (PowerPoint:
File > Export > Create PDF; Google Slides: File > Download > PDF) and where to put it, then wait. Record the exact source path, title, pages/slides actually read and date.
Never claim an absent original deck was read because a saved note names it.

If the student explicitly asks to organise existing saved notes, label the result notes-derived,
list those note paths and preserve their reported source references as unverified against the
original. Do not create new slide claims or pretend missing slide images were inspected.
Using saved notes for an assignment follows **Source provenance** in the shared rules and the
`module-briefer` contract, including explicit brief/student acceptance.

Head each file with:

```
Study note: not a citable source.
Sources read: <original deck paths and locators, or saved note paths and headings>
Source route: <original deck / notes-derived; original not checked>
Prepared: <date>
```

Cite the underlying slide or original source only when its details and support are verified.
A saved-note reference alone does not establish that verification.

## Mark the taught terms

Wrap a key term in `==highlight==` on first appearance, using bold inside a formal definition:

```
==**Example term (alternative name)**== is a plain-language definition taken from the opened
source. (<opened source locator>)
```

The example above illustrates formatting, not permission to add theory without a source.
Highlight terms, not whole claims. The corpus uses these spans and headings from eligible
Markdown notes; headings contribute a weaker indication when a note has no highlights.

After adding, editing or deleting notes, run:

```
pwsh -File .claude/scripts/build-corpus.ps1
```

It always rebuilds the small active corpora, deduplicates source paths, excludes guide/admin
files and writes a sources manifest. Its module-specific terms aid screening, not citation or
proof that all terms were taught.

## What a note contains

- the opened source's structure and plain-language definitions
- each framework's purpose, using the module's terminology
- worked examples only when the source gives them, preserving numbers and method
- a factual locator on every factual line: deck/page/slide when checked, or a clearly marked
  saved-note heading/line locator on the notes-derived route

Nothing enters the note from memory as if it came from the source. Do not invent examples.

## The gap list

End every note with:

```
## Not covered by the sources read

- <named concept not explained in the opened material>
- <missing deck/image or unverified reported source, with the exact action>
- <what needs research before the assignment>
```

Keep unresolved provenance gaps even when the student accepts notes for a specific task.
