# Lessons ledger

What marks, marker feedback and our own misses have taught the pipeline. Every role reads this file
(rule in `.claude/pipeline-rules.md`) and applies entries tagged with its role and the current task
type. Style lessons from the student's own edits live in `My Writing/student-edits.md`, not here.

The lead adds and updates entries without being asked, under "Learning from marks and feedback" in
`CLAUDE.md`.

## How entries work

- **Task:** the task type it applies to (essay, report, literature review, reflection, presentation,
  group section, workbook, or any). Do not apply a lesson outside its task type.
- **Roles:** the roles that apply it.
- **Evidence:** assignment, mark, the feedback point and where it shows in the submitted text.
- **Caught by us?:** whether an earlier report of ours flagged it. Yes means a follow-through lesson
  (the warning must be harder to ignore); no means a detection lesson (a check must change).
- **Status:** `open` (not yet tested on a new matching task), `held` (the next matching feedback did
  not repeat it), `recurred` (it came back, so the rule failed and needs a stronger fix) or
  `promoted` (written into the named role file, which now owns it). Promote only when a lesson
  recurs on a second assignment or is plainly general.
- **Tested on:** each later matching assignment and its outcome.
- **Weak feedback:** some feedback is generic or pasted across students. A comment that could fit
  any submission and points at nothing in this one is weak evidence: log it only when the
  submitted text shows the problem, label it generic, and never promote a lesson on it alone.
  Specific comments, inline annotations and per-criterion scores carry the weight.


## Across assignments

No entries yet. The first marks or feedback the student reports start this ledger.
