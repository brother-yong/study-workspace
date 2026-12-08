---
name: draft
description: Runs the assignment pipeline with plan and content approval stops, then verified delivery.
disable-model-invocation: true
---

# /draft: run the assignment pipeline

Assignment: **$ARGUMENTS**

Read `CLAUDE.md`, `.claude/student-profile.md` and `.claude/pipeline-rules.md`.
Delegate to owning roles with allowed saved paths and no drafting conversation.
The two mandatory approvals are the plan and content handoff. Missing required sources, unclear
AI permission, contradictory instructions or unresolved student decisions can stop dependent work.

Default to the lean run in pipeline-rules: steps 0 to 3, verification, cutting and rhythm, export
and layout, then one vetter pass on the final file before STOP 2. The hash, frozen-copy, handoff,
evidence-refresh and split-verdict parts of steps 4 to 6 apply only when the student asks for the
full audit trail.

## 0. Brief and policy

Delegate `Templates/Brief Reader.md`. Extract the full brief and current lecturer guidance
(both in `Modules/<module>/Briefs/`),
exact AI wording, word-count basis/range, covers and submission requirements. Ask the student
about contradictions before acting. State the permitted branch and map each planned activity to
the exact policy; scaffolding and critique are not automatically allowed under a blanket ban.

## 1. Module and voice

Launch module-briefer, reporting material actually read under the shared Source provenance
contract. A missing required deck stops work unless the brief/student explicitly accepts
provenanced notes. If voice-spec is absent, launch voice-profile; under three samples report its
refusal and continue without an invented spec.

## 2. Plan: STOP 1

Launch planner with brief, module briefing, mode and scope. Print coverage, budgets, claims,
evidence, complexity notes and both closing lists. Wait; a bare "go" approves the plan.

## 3. Draft

Launch drafter with the approved plan and permitted inputs. It saves the draft or permitted
`-reference-DO-NOT-SUBMIT.md` scaffold, plus working authority. Scaffolds never enter submittable
delivery. Restricted activities stay inside exact permission.

## 4. Verify, cut, rhythm

Fact-checker and challenger assess the same saved path/hash and scope, independently and in
parallel where tools allow. Fact-checker saves `<name>-fact-check.md`; the editor inserts markers
before rewrites. Judge evidence and preserve substantive decisions for the student.
Before any accepted rewrite/style pass, the editor preserves the exact verified source checkpoint
and records path/hash in evidence/handoff, then saves the edit diff. Reuse an identical backup.
Apply one challenger round and one scoped fact-check after accepted fixes, per shared loop caps.
Condenser then humanizer run only where the exact policy permits; humanizer is once per unchanged
passage, with scope/version logged.

## 5. Content vet: STOP 2

Cold fact-checker refreshes evidence after style/objective edits by comparing the verified saved
version and change diff, rechecking changed claims only and binding inherited checks to the current
hash. This does not repeat challenger/style. Vetter receives saved source, brief, approved
plan/mode/scope and that evidence report, not the drafting conversation. Request CONTENT PASS/FAIL.
Export is not required for this phase.
Authorized compliance fixes receive one recheck; report the number of passes.
Print every unresolved marker as a numbered actionable checklist, the actual count/basis, scoped
findings, source links and changes-log path. Obtain content approval and explicit marker decisions before finalization.

## 6. Finalize and delivery vet

Follow `Artifact authority and delivery contract` in pipeline-rules:
content approval -> marker disposition -> final snapshot -> export -> layout -> final file verification.
Drafter/delegated editor produces the snapshot and required exports from the current designated
authority; preserve the working version. Record paths/hashes and decisions in `<name>-handoff.md`.
Unaccepted GAP/CHECK markers block submittable export. Clean-freak performs its bounded layout pass
before vetter's DELIVERY verdict. Only DELIVERY PASS permits a readiness claim.

## 7. Typed check and status

For hand-typed submissions compare copied-back `<name>-typed.md` with the recorded final text
snapshot using `git diff --no-index --word-diff <name>-final.md <name>-typed.md`; inspect changed
words and marker losses, and log style lessons in `My Writing/student-edits.md`. Ask whether the work
was submitted before updating `Tracker.md` to done.
