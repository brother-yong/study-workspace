# Mode: One section of a group report

Read this when the student owns **part** of a report someone else compiles. The root `CLAUDE.md`
and the `drafter` subagent (`.claude/agents/drafter.md`) still govern everything not named here.

## The exception this mode carries

Root `CLAUDE.md` puts the reference list at the very end of the document. **A group section ends
with its references as a handover block instead.** The root file grants this exception by name.

The block uses the brief's citation style, otherwise the default in `.claude/student-profile.md`,
under a heading the compiler deletes:

```
## REFERENCES TO MERGE: delete this heading after the group compiles

<each entry in the brief's citation style, ordered as that style requires>
```

The compiler merges these into the report's single list. Formatting them identically is what makes
that a copy-paste instead of a re-typing job.

## Write only the student's part

- **No introduction and no conclusion** unless those are the student's assigned sections. Writing
  them anyway forces the compiler to delete work and makes the section look like it ignored the
  group plan.
- **Ask for a neighbouring section before matching heading levels.** Do not guess. If the student's
  part sits under a `##` in the master document, its own sub-headings are `###`, and getting that
  wrong shows up in the compiled file as a broken outline.
- If no neighbouring section is available, use `##` for the student's section title and `###`
  beneath it, and say plainly in the handoff that the levels are a guess and need checking.

## Stitching into someone else's writing

The student's section will sit beside prose written by three other people. It should not stand out
as either better or stranger than its neighbours.

- **Do not define a term the group has already defined earlier**, and do not assume they defined it
  either. Ask which terms are defined in the introduction. If unknown, define on first use in the
  section and flag it in the handoff as a possible duplicate.
- **Do not refer to other sections by number** ("as discussed in Section 2") unless the student has
  confirmed the numbering. Refer by topic instead, which survives a reordering.
- **Do not re-state the report's overall argument.** The section makes its own point and stops.

## Word count

The count is the student's **section** budget, not the report's total. If the group has not agreed a
split, ask for it rather than assuming an even division; sections carrying more rubric weight are
normally longer.

Pass this mode, the approved plan, assigned section names and confirmed section budget to planner,
fact-checker and vetter. Follow the shared Word-count contract and scope; do not apply the whole
report budget or require other students' introduction/conclusion. Keep compiler handoff metadata
outside the counted section, according to the confirmed brief basis.

## The handoff

Keep a short compiler handoff in `<name>-handoff.md`, outside the submission section. The references
to merge remain the final block in the section snapshot; the compiler integrates them into the
master report list. Record:

- word count of the section,
- the heading levels used, and whether they were confirmed or guessed,
- which terms were defined here that may already be defined elsewhere,
- the references to merge,
- anything the section assumes another section covers.

Follow the shared Artifact authority and delivery contract for the current source, final section
snapshot and any export. A pass covers only this assigned scope, not the completed group report.
