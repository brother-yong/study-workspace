# Workflow

The map of this workspace. The root [CLAUDE.md](CLAUDE.md) governs orchestration;
[pipeline-rules.md](.claude/pipeline-rules.md) is the shared contract.
Folder guides apply within those rules. Direct student instructions take precedence.

## Assignment chain

`/draft <assignment>` follows [.claude/skills/draft/SKILL.md](.claude/skills/draft/SKILL.md)
and enforces the two stops. The AI-use policy from the brief governs every step.

The default is the lean run in pipeline-rules, which skips the hash, handoff, evidence-refresh and
split-verdict steps below unless the student asks for the full audit trail.

```
Read brief and AI policy
  -> module briefing with source proof
  -> research if needed
  -> voice evidence/spec, when available
  -> planner + deliverable mode
  -> STOP 1: student approves the saved plan
  -> draft or permitted study scaffold
  -> fact-checker + challenger, independent read-only checks
  -> accepted findings and marker disposition under shared rules
  -> permitted prose editing only: condenser -> humanizer once per unchanged passage
  -> content vetting -> CONTENT PASS or findings
  -> STOP 2: student receives evidence and approves content
  -> marker disposition -> approved final snapshot
  -> export -> layout -> final file verification -> DELIVERY PASS
  -> typed-back comparison when the student retypes
```

Content vetting does not require an export. Delivery verification checks the final exported file
after layout. A CONTENT PASS is not a claim that an unverified delivery file is ready.
Restricted AI use follows its exact permitted scope; a study scaffold never receives prose
humanisation. See the shared AI-use contract before routing either style role.
See **Artifact authority and delivery contract** and **Verification evidence** in the shared
rules for the exact requirements, findings policy and permitted repairs.

Record authority, plan/mode, source evidence, counts, marker disposition, snapshot/export
paths and hashes in `Modules/<module>/Work/<assignment folder>/<name>-handoff.md`.
The independent claim/source record is `<name>-fact-check.md`.
Compare `<name>-typed.md` against the exact approved final snapshot path recorded in the
handoff, rather than assuming an older file named `-final.md` is current.

## Steps and governing files

| Step | Governing file |
|---|---|
| Read brief and lecturer guidance | [Brief Reader](Templates/Brief%20Reader.md) |
| Establish module sources and save source proof | [module-briefer](.claude/agents/module-briefer.md), [Modules Folder Guide](Modules/Modules%20Folder%20Guide.md) |
| Research and citations | [citation-rules](.claude/citation-rules.md) |
| Voice provenance and measurements | [voice-profile](.claude/agents/voice-profile.md) |
| Plan, budget and STOP 1 | [planner](.claude/agents/planner.md) |
| Draft approved scope | [drafter](.claude/agents/drafter.md) |
| Presentation deliverable | [presentation-script mode](Templates/presentation-script.md) |
| One part of a group report | [group-section mode](Templates/group-section.md) |
| Verify facts and source support | [fact-checker](.claude/agents/fact-checker.md) |
| Challenge reasoning and scope | [challenger](.claude/agents/challenger.md) |
| Cut filler, then rhythm once | [condenser](.claude/agents/condenser.md), [humanizer](.claude/agents/humanizer.md) |
| Content and delivery gates, STOP 2 | [vetter](.claude/agents/vetter.md) |
| Whole-draft review, only when requested | [reviewer](.claude/agents/reviewer.md) |
| Layout of designed artifacts | [clean-freak](.claude/agents/clean-freak.md) |
| Study notes | [Note Maker](Templates/Note%20Maker.md) |
| Any other file job: brief reading, notes, workbooks, small edits, markers | [editor](.claude/agents/editor.md) under the sheet for that job |

Which model each role runs on is the "Roles and models" table in [CLAUDE.md](CLAUDE.md).

Verification roles get the saved artifact, brief, source evidence and module sources, never the
drafting conversation. Their findings use evidence and fixes, not predicted marks or bands.
Layout work preserves content and is followed by final file verification.

## Small edits

Use the canonical small-edit routing table in [CLAUDE.md](CLAUDE.md) and the shared
authority/AI-use rules. Do not bypass delegation, saved-file verification or scope-specific
checks because an edit is small.

## Scripts

| Script | Purpose |
|---|---|
| [check-draft.ps1](.claude/scripts/check-draft.ps1) | Mechanical evidence over verified text, using the saved count/scope contract |
| [check-citations.ps1](.claude/scripts/check-citations.ps1) | Mechanical citation/reference diagnostics; source support still needs independent evidence |
| [build-corpus.ps1](.claude/scripts/build-corpus.ps1) | Rebuild module-specific terms and source manifests from eligible Markdown notes |
| [set-docprops.ps1](.claude/scripts/set-docprops.ps1) | Set permitted author metadata on an exported Office file |
| [check-workspace.ps1](.claude/scripts/check-workspace.ps1) | Health check: role models, dead paths in the rule files, junk, tools, lead memory index |

The corpus scans each `Modules/<full module>/` folder (its Module Expert, `Notes/` and `Slides/`),
skipping its `Briefs/` and `Work/` subfolders and excluding guide/admin files.
It rebuilds every run so edits and deletions are reflected. Highlights and headings are
screening aids, not original slide verification; another module's list grants no permission
to call a term taught in this module. Recheck highlighted terms after note changes.

## Module hubs

| Module | Notes hub | Rulebook |
|---|---|---|
{{MODULE_ROWS}}

Each module folder holds `Slides/`, `Notes/`, `Briefs/` and `Work/` beside its Module Expert file.
Retired modules are under `Modules/_archive/`; use them only if the student names them.
To add a module, follow [Modules Folder Guide](Modules/Modules%20Folder%20Guide.md) and
[TEMPLATE Module Expert](Modules/TEMPLATE/TEMPLATE%20Module%20Expert.md), then add a row to the
table above.

Readable original decks are preferred. Missing required sources stop the topic unless the brief
or student explicitly accepts the saved-notes route, with provenance recorded. Any inventory is
in each Module Expert file; a note's slide reference is not proof its deck exists.
