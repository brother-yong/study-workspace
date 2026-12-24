# Workflow

The map of this workspace. The root [CLAUDE.md](CLAUDE.md) governs orchestration;
[pipeline-rules.md](.claude/pipeline-rules.md) is the shared contract.
Folder guides apply within those rules. Direct student instructions take precedence.

## Assignment chain

`/draft <assignment>` follows [.claude/skills/draft/SKILL.md](.claude/skills/draft/SKILL.md)
and enforces the two stops. The AI-use policy from the brief governs every step.

This is the lean run, the default in pipeline-rules ("Lean run (default)"):

```
Read brief, lecturer decks and AI policy (clarifications saved into the brief file)
  -> module briefing with source proof
  -> research if needed
  -> voice spec, when available
  -> planner + deliverable mode
  -> STOP 1: student approves the saved plan
  -> draft or permitted study scaffold
  -> fact-checker + challenger, independent read-only checks
  -> objectively correct fixes applied, one scoped fact-check, then stop
  -> permitted prose editing only: condenser -> humanizer once per unchanged passage
  -> export -> layout (clean-freak)
  -> one vetter pass on the finished file
  -> STOP 2: student gets the count, findings and numbered marker checklist
  -> student's final or retyped text compared with the last workspace version
  -> submission confirmed -> feedback pending -> mark and feedback logged as lessons
```

Restricted AI use follows its exact permitted scope; a study scaffold never receives prose
humanisation. See the shared AI-use contract before routing either style role.
The fact-checker's claim and source record is `<name>-fact-check.md`, and every edit is logged
in `<name>-changes.md`, both in `Modules/<module>/Assignment/<assignment folder>/`.

**Full audit trail, only when the student asks:** SHA256 hashes, frozen verified copies,
`<name>-handoff.md`, the post-style evidence refresh, a separate final snapshot and split CONTENT
and DELIVERY verdicts. See **Artifact authority and delivery contract** in the shared rules.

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
skipping its `Briefs/` and `Assignment/` subfolders and excluding guide/admin files.
It rebuilds every run so edits and deletions are reflected. Highlights and headings are
screening aids, not original slide verification; another module's list grants no permission
to call a term taught in this module. Recheck highlighted terms after note changes.

## Module hubs

| Module | Notes hub | Rulebook |
|---|---|---|
{{MODULE_ROWS}}

Each module folder holds `Slides/`, `Notes/`, `Briefs/` and `Assignment/` beside its Module Expert file.
Retired modules are under `Modules/_archive/`; use them only if the student names them.
To add a module, follow [Modules Folder Guide](Modules/Modules%20Folder%20Guide.md) and
[TEMPLATE Module Expert](Modules/TEMPLATE/TEMPLATE%20Module%20Expert.md), then add a row to the
table above.

Readable original decks are preferred. Missing required sources stop the topic unless the brief
or student explicitly accepts the saved-notes route, with provenance recorded. Any inventory is
in each Module Expert file; a note's slide reference is not proof its deck exists.
