# Study Workspace: Codex runtime adapter

`CLAUDE.md` is the canonical workspace rulebook. Read it, `.claude/student-profile.md` and
`.claude/pipeline-rules.md` at the start of work, then the instruction sheet for the current step.
This adapter changes only how Codex executes that rulebook; it must not copy or redefine its
workflow, gates or policies. The student's direct instructions outrank these files.

## Runtime differences

- Follow the hard rules in `CLAUDE.md`, including no em dash, no en dash between words and no
  double hyphen standing in for a dash.
- Use actual subagent tools when available. Launch each role with no forked conversation history
  (for example `fork_turns: "none"`), its role file in `.claude/agents/` or its instruction sheet,
  and only the saved input paths that role is allowed. Do not include the drafting conversation,
  the lead's memory or a summary of the writer's reasoning.
- The `opus` / `sonnet` model names and agent frontmatter are Claude settings, not Codex model
  requirements. Use the available Codex model unless the student selects one.
- If no subagent tool is available, reopen the role file and saved inputs in separate passes,
  keep the roles' authorities separate, and tell the student these were in-session checks, not
  independent cold reviews. Re-reading does not erase the drafting context; never claim it does.
- Slash commands such as `/draft` and `/think` are Claude skills in `.claude/skills/`. In Codex,
  when the student types one, read that skill file and follow it.
- Use available file, PDF, web, Office and document tools honestly. If a required tool or readable
  deck is unavailable, follow the canonical stop or explicitly accepted notes route rather than
  asserting that an unopened file was read or a check was performed.

For role order, source provenance, exact AI permissions, markers, approved scope, verification,
small edits, submission status and asking for marks and feedback, follow `CLAUDE.md` and
`.claude/pipeline-rules.md` directly. Do not keep a second policy here.
