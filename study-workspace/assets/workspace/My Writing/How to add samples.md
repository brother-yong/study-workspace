# Voice samples

Place your own writing in `My Writing/samples/`. The `voice-profile` role measures verified prose
and writes `My Writing/voice-spec.md` once it is built; the drafting and rhythm roles load it.

## What counts

At least three independent eligible samples are needed. A report, essay or reflection you wrote
is useful, and different types help establish the limits of the profile. A PDF and its extracted
text count as one sample.

Confirm who wrote each sample and any AI assistance or rewriting. A substantial rewrite can be
used with that limitation recorded. Unedited generated output, template prompts and other
people's speech are excluded. Typos or apparent AI style cannot establish authorship.

PDFs are welcome, but the profile role must extract the student's prose into a saved UTF-8 text
file and verify it against the original before running the text checker. If extraction is
unreadable or incomplete, supply a readable original or your own text copy.

## How the profile is built

Use `.claude/agents/voice-profile.md` for the complete extraction, authorship and measurement
contract. A build records original and verified-text paths/hashes, exclusions, methods and
evidence scope. Rebuild when the samples change. If a sample that an earlier profile used is no
longer in the folder, keep the old profile, report the gap, and do not invent replacement text or
rewrite earlier metrics to fit the files that remain.
