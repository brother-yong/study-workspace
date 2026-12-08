# Mode: Presentation script

Read this when the deliverable is something the student will **say out loud**, not hand in to be
read. The root `CLAUDE.md` and the `drafter` subagent (`.claude/agents/drafter.md`) still govern
everything not named here.

## The exception this mode carries

Root `CLAUDE.md` mandates formal third-person academic register. **A presentation script uses
spoken register instead.** The root file grants this exception by name; it applies to this
deliverable only, and nothing else in the workspace inherits it.

Spoken register means:

- Sentences a person can say in one breath. Shorter than written prose, not casual.
- Contractions are fine. First person ("I'll show", "we found") is fine where the brief expects
  the student to be presenting their own work.
- Signposting out loud is fine and normally good ("that covers the demand side, now the cost
  side"). In an essay this would be padding; in a script it's how a listener keeps their place.
- No parenthetical asides, no semicolons, no stacked subordinate clauses. A listener cannot
  re-read.

What does **not** change: no invented facts, no fabricated sources, the vocabulary ceiling, and
every claim still traceable to module material or a real source.

## Word budget

Use **130 words per minute** as a planning estimate, not a brief-owned compliance limit.
A 5-minute slot is roughly 650 words. Confirm the slot and planned rate with the student.

If the brief states its own word count, **the brief's number wins**; use it and tell the student
the two figures disagree, so they can decide whether to trim or speak faster.

Budget per slide, not just per script. A slide that needs 40 seconds gets about 85 words.

Pass this mode, approved slide/time budget and spoken scope to planner, fact-checker and vetter.
Count spoken prose, excluding labels, timing notes, cues, on-slide text, references and handoff
metadata unless the brief explicitly includes them. Use the shared Word-count contract; an unstated
tolerance is UNKNOWN, not an assumed percentage. Preserve metadata separately from the final
spoken-text comparison snapshot.

## Structure

Write it slide by slide:

```
## Slide N: <slide title>
(~<n> words, ~<n> seconds)

<what the student says, as they would say it>

[Cue: <what to click, point at, or hold up, only if needed>]
```

Rules for the slide content itself:

- The script is what is **spoken**. Slide text is the headline, not the paragraph. Never write a
  slide the student would just read aloud; a marker notices immediately.
- If the brief asks for the slides too, give the on-slide text separately and keep it to a heading
  plus a few short lines, or a figure placeholder per `.claude/agents/drafter.md`.

## Citations in a spoken script

The student should not read out a formatted reference. Attribute out loud and put the full citation in a
reference list at the end of the script document:

- Spoken: "Example Agency's 2016 investigation found…"
- Reference list: the full entry in the brief's style, otherwise the default in
  `.claude/student-profile.md`.

If the brief requires on-slide citations, put a short form on the slide ("Example Agency
2016") and the full entry in the list.

## Delivery notes the student actually needs

Put delivery notes in `<name>-handoff.md`, outside the spoken snapshot. If included in the working
script, place them before its final reference list and label them as unspoken metadata:

- total word count and the speaking time it implies at 130 wpm,
- which slides run long and what to cut first if they are over time,
- any term they will need to define out loud, and the one-line plain definition to use.

Follow the shared Artifact authority and delivery contract for current native/script authority,
accepted spoken snapshot and any required slides/media export. A timing estimate is not evidence
that a recording or slide file was checked.
