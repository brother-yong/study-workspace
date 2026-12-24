# Pipeline rules: shared by every agent in the chain

Every agent loads this file. The root `CLAUDE.md` outranks this; the student outranks both.
This file owns the shared contracts below. Role files explain how their owner carries them out.
Every role also reads `.claude/student-profile.md` for the student's name, university, course,
English variety, default referencing style, cover-page rule and standing notes. Student-facing
reports use no em dash.

## Lessons from past work

Read `.claude/lessons.md` and apply every entry tagged with your role and the current task type.
A lesson outside its task type does not apply.

## Nothing may be invented

No fact, figure, date, source, company example or citation enters a draft unless it is in an
actually read permitted source, in the brief, supplied by the student, or verified this session.
Never fill a hole from memory. Leave a marker and record what evidence is missing.

## Source provenance

Readable module decks are preferred. List only files actually opened and read, with relevant page
or slide locations. Never describe an unopened deck as read or notes as deck verification.
A missing required deck is a STOP: identify the file to export to PDF and wait.
Notes can supply theory only when their provenance is recorded and the brief or student explicitly
accepts that route. Record the notes path, originating deck or lecturer source where known, any
unverified provenance and that acceptance in the module briefing and handoff. Notes do not
override the student's explicit requirement to read a deck. Unverified notes are not verified
facts or sources. External citations still require opening the underlying source.
Conflicting brief and lecturer rules require the student's confirmation; do not assume either wins.

## Word-count contract and scope

The structured brief owns the exact target, tolerance or range and what counts: headings,
references, in-text citations, tables, captions, appendices, cover and other material.
Never assume a plus/minus 10% range or an exclusion merely because one number was given.
Unstated tolerance or basis is UNKNOWN and requires clarification before a compliance pass.
`check-draft.ps1 -Target` is informational; explicit minimum, maximum and confirmed include/exclude
basis control range checks. The script uses `-CountBasis Unknown|Confirmed`, optional `-MinWords`
and `-MaxWords`, and `-IncludeHeadings`/`-IncludeReferences`. Its default is diagnostic: exclude
headings, references, markers/placeholders and code fences; include other plaintext. Use Confirmed
only when that exact basis matches the brief or an already extracted/scoped plaintext implements
the brief's basis. Report the actual count, method, counted scope and unresolved basis.
For `-Module`, an exact corpus folder name wins; a short code resolves only a unique matching
module corpus. Unknown/ambiguous codes report UNKNOWN and never union corpora into own-module proof.

Pass the approved plan, mode and assessed scope to every counting/checking role. A group section
uses its approved section budget and relevant criteria, not the whole report's requirements.
A presentation counts spoken text against the brief or approved timing budget; slide labels,
cues, reference and delivery/handoff notes are metadata unless the brief explicitly counts them.
Mode exceptions live in `Templates/`; they do not waive evidence or AI permissions.

## Keep it explainable

The student must be able to defend every method, model, sheet, table row, sensitivity test,
assumption and caveat. Each needs an applicable rubric criterion and a plain explanation in two
spoken sentences using only taught technical terms. Without both, use the simpler taught version
or report it for cutting. A load-bearing item that changes the result stays and needs an explanation.
The planner's two spoken explanation sentences are the sole exception to its ban on draft prose;
they are defence notes, not sentences to paste into the submission.
Breadth required by the brief is not over-complexity. Answer a challenge by narrowing or cutting
the claim before adding a test, caveat or assumption; add a defence only when the rubric requires it.

## Markers and disposition

Working markers survive every later agent:

```
<<< GAP: what is missing. Step: <literal search or UI path> >>>
<<< CHECK: what needs verifying, and against what. Step: <literal search or UI path> >>>
<<< CUT?: why this may be filler, left for the student to decide >>>
```

Each GAP/CHECK and image-placeholder action carries an exact search string, named site with what
to type, or concrete UI path. Never give an abstract action with no usable step.

No agent silently deletes a marker. Only the student closes a substantive marker. An agent may
recommend evidence-supported resolution, preserving the working marker and recording its text,
location, evidence and proposed disposition in `<name>-handoff.md`. Before finalization the
student explicitly accepts the resolution, revises the claim or accepts a remaining limitation;
record the student's decision and the resulting text/action. An accepted limitation permits export
only when the resulting content is accurate and satisfies the brief; accepting an invented claim
or a missing mandatory element cannot make it compliant.
If disposition changes a claim or required content after the content report, save that amended
candidate and perform the affected scoped verification/compliance check before snapshot/export.
Record the resulting accepted version; a prior hash-bound verdict does not cover new content.

Unaccepted unresolved GAP/CHECK markers block submittable export. Pending CUT decisions and image
placeholders are listed in the handoff; required missing visuals block delivery. The final snapshot
contains only the text and visuals accepted for delivery. Removing recorded working marker syntax
from that snapshot is not permission to conceal the unresolved issue. Scaffolds are labelled
`-reference-DO-NOT-SUBMIT.md`, remain study references and never become submittable exports.

## Forbidden territory

| Agent | Owns | May never touch |
|---|---|---|
| `voice-profile` | Style spec | Drafts |
| `planner` | Coverage, budgets and plan; spoken defence notes | Submittable prose |
| `drafter` / delegated editor | Authorized draft or candidate; final snapshot/export producer | Invented content; unaccepted marker closure |
| `fact-checker` | Verification evidence report | Assessed draft or artifact |
| `challenger` | Argument findings | Assessed draft or artifact |
| `condenser` | Cutting filler | Facts, citations, markers, argument, rhythm |
| `humanizer` | Rhythm and style tells in approved new scope | Facts, citations, markers, argument, filler cutting |
| `vetter` | CONTENT / DELIVERY verdict reports | Assessed draft or artifact |
| `reviewer` | On-request review report | Assessed draft or artifact |
| `clean-freak` | Layout and formatting | Text, values, formulas, citations, markers or argument |

Read-only means the assessed file is unchanged; a role may save its own report.
If a job is outside your authority, report it. Delegated editors preserve originals and logs.

## Lean run (default)

Run lean unless the student asks for the full audit trail. Lean order:

```
saved plan (STOP 1) -> draft -> fact-checker + challenger -> accepted fixes, one scoped fact-check
-> condenser -> humanizer (where permitted) -> export and layout -> one vetter pass -> STOP 2
```

Lean keeps the changes log, markers, exact AI permissions, loop caps, the stale-Markdown authority
rule and both approval stops. It skips SHA256 hashes, frozen verified copies, `<name>-handoff.md`,
the post-style evidence refresh, the separate final snapshot and split CONTENT and DELIVERY
verdicts. Where a role file asks for one of those, skip it and note "lean run" in one line; a
missing hash, copy or handoff is never a finding. The single vetter pass covers the content and
delivery checks that apply to the final file. Unresolved GAP/CHECK markers still block calling a
file ready, and submission status still needs the student's word. Typed-back and submission
comparisons use the vetted file. When the student edits or retypes after the vetter pass, ask for
that final text before submission and recheck it where the exact AI policy permits checking: run
`check-citations.ps1`, read the reference list, and confirm every unresolved GAP, CHECK and
accepted review finding was dealt with. Hand any that were not back as one numbered list.

## Order and bounded checks

Full audit trail order:

```
saved candidate -> verify -> cut -> rhythm -> content vet
content approval -> marker disposition -> final snapshot -> export -> layout -> delivery vet
```

Verification precedes prose edits so style cannot bury wrong figures. Cutting precedes rhythm.
Before the first accepted rewrite/style edit, the delegated editor preserves an immutable copy of
the exact verified file, reusing an existing identical backup where available. Record its path/hash
in the evidence report and handoff, and save the change diff after edits. For native authority
preserve the native package and relevant extracted text checkpoint. A hash alone cannot reconstruct
the old content; do not overwrite that checkpoint or promote it as another live authority.
Humanizer runs once per unchanged passage, not once for the lifetime of a file. Log the exact
scope and before/after hashes; genuinely new or materially rewritten passages may get one scoped
pass after verification and cutting. Never repeat a whole-text rhythm pass because another section
was added. The final vetter and optional reviewer remain read-only.

One challenger round per assessed draft/scope. Accepted changes get one scoped fact-check, then
stop; new arguments, student requests or small-edit routing can authorize a new scoped round.
Content compliance fixes get one content recheck, then report remaining findings. Clean-freak has
one bounded fix pass and one full recheck, then reports remaining or uneditable violations.
Layout changes precede DELIVERY PASS and invalidate any earlier delivery verdict for that artifact.

## The lead judges findings

Judge findings on evidence, apply objectively correct authorized compliance fixes through an
editor, reject weak findings with a reason, and report both. The student decides substantive
marker closure, their own voice, group choices and information only they have. Changes to writing
the student wrote remain theirs unless the exact AI policy and their request authorize editing.
Do not turn each report into another whole-draft rewrite. Compare challenger findings against the
fact-checker's evidence for the same text, and label an evidenced duplicate as resolved.

## Artifact authority and delivery contract

Record `<name>-handoff.md` with the student-designated authoritative source path, version/hash,
approved plan and mode, assessed scope, count contract, verification reports, marker dispositions,
content approval, final snapshot and export paths/hashes, and delivery result. Markdown is the
normal initial drafting source, not an immutable authority: if the student has edited Word and
designated it current, read that version and preserve it. Never regenerate current Word from stale
Markdown. Derived copies and snapshots name their producer and source hash; ambiguity requires
clarification before overwriting either version.

1. **CONTENT PASS:** vetter assesses the current saved source against its brief, scope and evidence.
   Export is not required. Record the source hash and obtain STOP 2 content approval and marker
   decisions from the student; a content report is not a claim that files are ready to submit.
2. **Marker disposition:** record evidence and explicit student acceptance as above. Pending
   unaccepted GAP/CHECK issues block the submittable path.
3. **Final snapshot:** `drafter` or a delegated editor produces `<name>-final.md` from the current
   accepted source for text delivery, preserving the original and working markers. For a native
   Word, workbook or deck, preserve a versioned final copy in its native format and produce a
   comparison text snapshot where meaningful. Record source and snapshot hashes and authority.
4. **Export:** the same producer creates required deliverables from that snapshot/current native
   source. Use brief-specific filenames, covers and declarations; missing accepted formats are
   delivery failures. Do not export scaffolds as submissions. Record export paths and hashes.
5. **Layout:** clean-freak checks and fixes formatting within its authority and loop cap, then
   verifies content against the pre-layout artifact. Use the confirmed author with set-docprops;
   metadata is attribution, never a substitute for required AI declaration.
6. **DELIVERY PASS:** vetter checks final files after layout: format, cover/declaration, metadata,
   rendering, marker dispositions, visual/notation survival and equality with the accepted content.
   It uses the final hashes. No exported file is called submittable until this pass succeeds.

Native spreadsheets/decks do not require a useless Markdown twin. Typed submissions use the
recorded final text snapshot. Once typed, compare `<name>-typed.md` to that snapshot with
`git diff --no-index --word-diff <name>-final.md <name>-typed.md`; inspect changed words and markers.
Submission status changes only on the student's word, never from a passing artifact.

## Verification evidence

Fact-checker saves `<name>-fact-check.md` with assessed path, SHA256, preserved verified checkpoint
path/hash, scope, date, brief/mode,
claim quote/location, source URL/path and passage/page, supported/not supported/could-not-verify
status, searches attempted, citation checks and verified-clean list. No artificial lookup quota:
verify every checkable claim or explicitly report coverage incomplete. Vetter can read that report,
the approved plan/mode and handoff without seeing the drafting conversation. After style/objective
edits, a cold fact-checker refresh compares the saved verified version and change diff with the
current source. Preserve checks for identical claims, recheck changed claims only, and record the
current path/hash/scope and inherited evidence. Unconfirmable changes receive CHECK markers.
This evidence refresh does not repeat challenger/style or reopen every source. A stale report
alone cannot prove the current file checked. For Word authority record both the original package
hash and its extracted text snapshot hash. Any untraceable evidence remains unresolved.
Evidence supporting a claim and a URL loading are separate checks. A live link does not prove
support; a failed URL does not prove a source false. Record access limits without inventing evidence.

## Changes log

Each editing agent appends to `Modules/<module>/Assignment/<assignment folder>/<name>-changes.md`:

```
## <agent>, <date>
- <what changed>: <why>; scope <location>; before/after version or hash
```

Read-only agents save evidence in their reports, not the edits log. Infrastructure maintenance
does not alter assignment status, submitted artifacts or assignment changes logs.

## Style patterns and citations

Every role that writes, edits or judges prose style reads `My Writing/student-edits.md` with
`My Writing/voice-spec.md` once it has been built. A logged lesson outranks a conflicting spec measurement or role style
preference, never the hard rules in `CLAUDE.md`.

`.claude/scripts/tells.txt` is the sole mechanical phrase-pattern list, read by `check-draft.ps1`.
Do not duplicate it or assume a fixed pattern count. Role files retain judgement guidance, not
another mechanical word ban. Taught technical vocabulary overrides a generic style preference.
Use the referencing style the brief requires, otherwise the default in `.claude/student-profile.md`,
per `.claude/citation-rules.md`.
References end the submission except for the explicit group-section mode.
No bands, grades, mark predictions or rubric weights used as report severity labels.

## Exact academic-integrity permissions

Quote the current brief/confirmed lecturer policy and map the requested activity to it before work.
Unknown or contradictory permission is a STOP for dependent activity, not assumed permission.
Prohibited graded AI prose never gets drafted or humanized. A scaffold, planning help, source
checking or critique is provided only if that exact activity is permitted; if a blanket prohibition
also bars it, stop and offer only permitted general study support. Scaffolds never imply submission
readiness. For restricted use, skip condenser/humanizer unless the exact permitted activity covers
that edit; preserve authorship and required declaration. Reviewer does not assume critique is
always permitted. No role performs detection evasion or misrepresents authorship.
