# Mechanical checks over a SAVED draft. Reports data; it does not judge.
# The read-only vetter interprets these findings against the brief.
#
# Every check here exists because a self-assessed version of it did not bind.
# Nothing in this file asks the model whether it complied: it counts.
#
# Usage:
#   pwsh -File .claude/scripts/check-draft.ps1 -Draft "Modules/ABC1001 - Example Module/Assignment/A1/draft.md" `
#        [-Module "ABC1001 - Example Module"] [-Target 1500]
#        [-MinWords 1425] [-MaxWords 1575] [-CountBasis Confirmed]
#        [-IncludeHeadings] [-IncludeReferences]
# Module accepts the full folder name or a unique short code (for example ABC1001).
# Target is informational. Explicit brief bounds and a confirmed counting basis
# are required for a range verdict. Extract PDF/Word to plaintext first.

param(
  [Parameter(Mandatory)][string]$Draft,
  [string]$Module,
  [ValidateRange(0, 2147483647)][int]$Target = 0,
  [ValidateRange(0, 2147483647)][int]$MinWords,
  [ValidateRange(0, 2147483647)][int]$MaxWords,
  [ValidateSet('Unknown', 'Confirmed')][string]$CountBasis = 'Unknown',
  [switch]$IncludeHeadings,
  [switch]$IncludeReferences
)

$root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not [System.IO.Path]::IsPathRooted($Draft)) { $Draft = Join-Path $root $Draft }
if (-not (Test-Path -LiteralPath $Draft -PathType Leaf)) { Write-Error "Draft not found: $Draft"; exit 1 }
if ([System.IO.Path]::GetExtension($Draft).ToLowerInvariant() -notin '.md', '.txt', '.markdown') {
  Write-Error "Plaintext only (.md, .txt, .markdown). Extract PDF/Word content to plaintext first: $Draft"
  exit 2
}
$hasMin = $PSBoundParameters.ContainsKey('MinWords')
$hasMax = $PSBoundParameters.ContainsKey('MaxWords')
if ($hasMin -and $hasMax -and $MinWords -gt $MaxWords) {
  Write-Error "MinWords must not exceed MaxWords."; exit 2
}
$raw = Get-Content -LiteralPath $Draft -Raw -Encoding UTF8
if ($null -eq $raw) { $raw = '' }
if ($raw.Contains([char]0)) { Write-Error "Binary content detected. Extract to plaintext first."; exit 2 }

# --- Strip what does not count: reference list, image placeholders, code fences.
$body = $raw
if (-not $IncludeReferences) {
  $body = $body -replace '(?ims)^#{1,6}\s*(?:(?:reference list|references|bibliography)\s*|REFERENCES TO MERGE(?:\s*[:\u2013\u2014-].*)?)\r?$.*', ''
}
# The whole placeholder block is scaffolding, not prose. Matching <<<...>>> alone
# left the Shows/Action/Caption lines in the count and read ~200 words high, which
# is enough to report a false OUT OF RANGE.
$body = $body -replace '(?ms)^<<<\s*IMAGE PLACEHOLDER.*?^<<<\s*END PLACEHOLDER[^>]*>>>', ''
$body = $body -replace '(?ms)<<<.*?>>>', ''
$body = $body -replace '(?ms)^```.*?^```', ''

function Get-WordCount([string]$t) {
  if (-not $t) { return 0 }
  $stripped = $t
  if (-not $IncludeHeadings) { $stripped = $stripped -replace '(?m)^#{1,6}.*$', '' }
  $stripped = $stripped -replace '[*_`>\[\]#|]', ''
  return ([regex]::Matches($stripped, '\b[\w''-]+\b')).Count
}

Write-Host "=== 1. WORD COUNT ==="
$total = Get-WordCount $body
Write-Host "Plaintext words: $total"
$headingPolicy = if ($IncludeHeadings) { 'included' } else { 'excluded' }
$referencePolicy = if ($IncludeReferences) { 'included' } else { 'excluded' }
Write-Host "Counting basis: headings $headingPolicy; reference list $referencePolicy; markers, placeholders and code fences excluded."
Write-Host "All remaining plaintext included (tables, captions, appendices, cover text and in-text citations)."
Write-Host "This regex count may differ from Word or the submission platform; confirm the brief's basis and approved scope."
if ($Target -gt 0) { Write-Host "Target: $Target (informational; no assumed tolerance)" }
if ($CountBasis -ne 'Confirmed' -or -not ($hasMin -or $hasMax)) {
  Write-Host "Word-count compliance: UNKNOWN (supply the brief's explicit bounds and -CountBasis Confirmed)."
} else {
  $lo = if ($hasMin) { [string]$MinWords } else { 'no minimum supplied' }
  $hi = if ($hasMax) { [string]$MaxWords } else { 'no maximum supplied' }
  $within = (-not $hasMin -or $total -ge $MinWords) -and (-not $hasMax -or $total -le $MaxWords)
  $verdict = if ($within) { 'IN RANGE' } else { 'OUT OF RANGE' }
  Write-Host "Brief bounds: $lo to $hi; confirmed counting basis: $verdict"
}

Write-Host ""
Write-Host "=== 2. WORDS PER SECTION ==="
$sections = [regex]::Matches($body, '(?ms)^##\s+(?<h>.+?)$(?<b>.*?)(?=^##\s|\z)')
if ($sections.Count -eq 0) { Write-Host "(no ## sections found)" }
foreach ($s in $sections) {
  $h = $s.Groups['h'].Value.Trim()
  $w = Get-WordCount $s.Groups['b'].Value
  $pct = if ($total -gt 0) { [math]::Round(100 * $w / $total) } else { 0 }
  "{0,-52} {1,5} words ({2,2}%)" -f $h, $w, $pct | Write-Host
}

Write-Host ""
Write-Host "=== 3. PHRASE TELLS (HEURISTIC WARNINGS) ==="
$tellsFile = Join-Path $PSScriptRoot 'tells.txt'
$tells = Get-Content $tellsFile | Where-Object { $_ -and $_ -notmatch '^\s*#' }
$hits = 0
$lines = @(Get-Content -LiteralPath $Draft -Encoding UTF8)
for ($i = 0; $i -lt $lines.Count; $i++) {
  foreach ($t in $tells) {
    if ($lines[$i] -match [regex]::Escape($t)) {
      "  line {0,4}: {1}" -f ($i + 1), $t | Write-Host
      $hits++
    }
  }
}
if ($hits -eq 0) { Write-Host "  none" } else { Write-Host "  $hits hit(s)" }

Write-Host ""
Write-Host "=== 4. SENTENCE RHYTHM (HEURISTIC WARNINGS) ==="
# Flags runs of three sentences within +/-3 words of each other. Uniformity has no
# string to grep for, which is why the word list cannot catch it.
$paras = ($body -split '(?m)^\s*$') | Where-Object { $_.Trim() -and $_ -notmatch '^\s*#' -and $_ -notmatch '^\s*[-*\d]' }
$flagged = 0
$pn = 0
foreach ($p in $paras) {
  $pn++
  $clean = ($p -replace '\([^)]*\)', '' -replace '[*_`>\[\]#]', '').Trim()
  $sents = [regex]::Split($clean, '(?<=[.!?])\s+') | Where-Object { $_.Trim().Length -gt 0 }
  if ($sents.Count -lt 3) { continue }
  $lens = $sents | ForEach-Object { ([regex]::Matches($_, '\b[\w''-]+\b')).Count }
  for ($i = 0; $i -le $lens.Count - 3; $i++) {
    $w = $lens[$i..($i + 2)]
    if (($w | Measure-Object -Maximum).Maximum - ($w | Measure-Object -Minimum).Minimum -le 3) {
      "  para {0,3}: sentences {1}-{2} run {3} words: uniform" -f $pn, ($i + 1), ($i + 3), ($w -join '/') | Write-Host
      $flagged++
      break
    }
  }
}
if ($flagged -eq 0) { Write-Host "  no uniform runs" }

# CLAUDE.md asks for short-to-medium sentences. Long stacked-clause sentences are a
# separate failure from uniformity, and drafts trip this one far more often.
$long = @()
$pn = 0
foreach ($p in $paras) {
  $pn++
  $clean = ($p -replace '\([^)]*\)', '' -replace '[*_`>\[\]#]', '').Trim()
  $sents = [regex]::Split($clean, '(?<=[.!?])\s+') | Where-Object { $_.Trim().Length -gt 0 }
  foreach ($s in $sents) {
    $n = ([regex]::Matches($s, '\b[\w''-]+\b')).Count
    if ($n -gt 35) { $long += [pscustomobject]@{ Para = $pn; Words = $n; Text = $s.Trim() } }
  }
}
if ($long) {
  Write-Host "  sentences over 35 words: $($long.Count)"
  foreach ($l in ($long | Sort-Object Words -Descending | Select-Object -First 8)) {
    $snip = if ($l.Text.Length -gt 70) { $l.Text.Substring(0, 70) + '...' } else { $l.Text }
    "    para {0,3}  {1,3} words: {2}" -f $l.Para, $l.Words, $snip | Write-Host
  }
} else {
  Write-Host "  no sentences over 35 words"
}

Write-Host "  paragraph sentence lengths:"
$pn = 0
foreach ($p in $paras) {
  $pn++
  $clean = ($p -replace '\([^)]*\)', '' -replace '[*_`>\[\]#]', '').Trim()
  $sents = [regex]::Split($clean, '(?<=[.!?])\s+') | Where-Object { $_.Trim().Length -gt 0 }
  if ($sents.Count -eq 0) { continue }
  $lens = $sents | ForEach-Object { ([regex]::Matches($_, '\b[\w''-]+\b')).Count }
  "    para {0,3}: {1}" -f $pn, ($lens -join ' ') | Write-Host
}

Write-Host ""
Write-Host "=== 5. CITATIONS PER SECTION ==="
# A body section making an empirical claim with zero citations is the failure.
foreach ($s in $sections) {
  $h = $s.Groups['h'].Value.Trim()
  $c = ([regex]::Matches($s.Groups['b'].Value, '\([^)]*\b(19|20)\d{2}[a-z]?\b[^)]*\)')).Count
  $mark = if ($c -eq 0) { '  <-- none' } else { '' }
  "{0,-52} {1,3} citation(s){2}" -f $h, $c, $mark | Write-Host
}

Write-Host ""
Write-Host "=== 6. SPECIALIST PHRASES (HEURISTIC WARNINGS) ==="
if (-not $Module) {
  Write-Host "  (skipped: pass -Module to run)"
} else {
  $corpusDir = Join-Path $root '.claude/corpus'
  $moduleName = $Module.Trim()
  $own = Join-Path $corpusDir "$moduleName-terms.txt"
  $corpusProblem = "own-module corpus missing or module unknown: $moduleName"
  # A short module code resolves only when there is exactly one matching corpus.
  # Never merge candidates to make an ambiguous alias look like the own module.
  if (-not (Test-Path -LiteralPath $own -PathType Leaf) -and $moduleName -match '^[A-Za-z]{2,6}\d{3,5}$' -and (Test-Path -LiteralPath $corpusDir -PathType Container)) {
    $aliases = @(Get-ChildItem -LiteralPath $corpusDir -Filter "$moduleName - *-terms.txt" -File)
    if ($aliases.Count -eq 1) {
      $own = $aliases[0].FullName
      $moduleName = $aliases[0].BaseName -replace '-terms$', ''
      Write-Host "  Module alias $Module resolved to $moduleName."
    } elseif ($aliases.Count -gt 1) {
      $corpusProblem = "ambiguous module alias $Module ($($aliases.Count) corpora); supply the full module folder name"
    }
  }
  if (-not (Test-Path -LiteralPath $own -PathType Leaf)) {
    Write-Host "  UNKNOWN: $corpusProblem. No own-module conclusion; check the module name and build-corpus.ps1."
  } else {
    $taught = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    $otherTaught = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($line in Get-Content -LiteralPath $own -Encoding UTF8) {
      if ($line.Trim()) { $null = $taught.Add($line.Trim()) }
    }
    foreach ($f in Get-ChildItem -LiteralPath $corpusDir -Filter *-terms.txt) {
      if ($f.FullName -eq $own) { continue }
      foreach ($line in Get-Content -LiteralPath $f.FullName -Encoding UTF8) {
        if ($line.Trim()) { $null = $otherTaught.Add($line.Trim()) }
      }
    }
    Write-Host "  Own-module corpus: $moduleName (absence is not proof a term was untaught)."
    $stop = @('the','a','an','and','or','of','to','in','for','on','with','by','as','at','from',
      'is','are','was','were','be','been','being','has','have','had','this','that','these','those',
      'it','its','their','there','they','them','which','who','whose','can','cannot','could','will',
      'would','shall','should','may','might','must','more','most','much','many','such','than','then',
      'also','when','while','where','how','why','what','all','any','each','every','other','another',
      'over','under','into','out','up','down','not','no','nor','but','if','so','because','between',
      'through','during','before','after','above','below','rather','instead','however','though',
      'although','since','until','about','against','without','within','across','among','both',
      'either','neither','only','just','even','still','yet','well','make','makes','made','take',
      'takes','give','gives','does','do','did','said','say','says','one','two','three','first',
      'second','third','last','next','new','own','same','very','often','always','never','sometimes',
      'people','company','companies','business','businesses','firm','firms','work','works','used',
      'use','uses','using','need','needs','part','way','ways','time','times','case','cases','point',
      'points','fact','facts','result','results','example','examples','thing','things')
    $stopSet = [System.Collections.Generic.HashSet[string]]$stop

    $prose = ($body -replace '(?m)^#{1,6}.*$', '' -replace '\([^)]*\)', '' -replace '[*_`>\[\]#|]', '')
    $counts = @{}
    foreach ($sent in [regex]::Split($prose, '(?<=[.!?])\s+|\r?\n')) {
      $words = [regex]::Matches($sent, "\b[A-Za-z][A-Za-z'-]+\b") | ForEach-Object { $_.Value }
      for ($i = 0; $i -lt $words.Count; $i++) {
        foreach ($n in 2, 3) {
          if ($i + $n -gt $words.Count) { continue }
          $slice = $words[$i..($i + $n - 1)]
          # Proper nouns are exempt: a named firm is required, not jargon.
          if ($slice | Where-Object { $_ -cmatch '^[A-Z]' }) { continue }
          # Jargon is multi-word AND made of uncommon words. Requiring EVERY word to
          # be outside everyday English is what keeps this from flagging "rather than"
          # and "within the" - single-word checks were ~10-25% precision.
          if ($slice | Where-Object { $stopSet.Contains($_.ToLower()) }) { continue }
          if (-not ($slice | Where-Object { $_.Length -ge 6 })) { continue }
          $g = ($slice -join ' ').ToLower()
          if ($taught.Contains($g)) { continue }
          # Trim a trailing plural before giving up on it.
          if ($taught.Contains(($g -replace 's$', ''))) { continue }
          $counts[$g] = 1 + ($counts[$g] ?? 0)
        }
      }
    }
    $flaggedPhrases = $counts.GetEnumerator() | Sort-Object -Property @{E={$_.Value}; D=$true}, Name | Select-Object -First 25
    if (-not $flaggedPhrases) {
      Write-Host "  none"
    } else {
      Write-Host "  Candidate phrases absent from this module's corpus (ordinary English may appear):"
      foreach ($p in $flaggedPhrases) {
        $other = $otherTaught.Contains($p.Key) -or $otherTaught.Contains(($p.Key -replace 's$', ''))
        $label = if ($other) { 'OTHER MODULE ONLY' } else { 'NOT FOUND IN CORPORA' }
        "    {0,3}x  {1} [{2}]" -f $p.Value, $p.Key, $label | Write-Host
      }
    }
  }
}

Write-Host ""
Write-Host "=== 7. FORMATTING TELLS (HEURISTIC WARNINGS) ==="
$curly = ([regex]::Matches($raw, '[‘’“”]')).Count
# Flag dash use for manual scope/quotation checks, not a script-level verdict.
# Numeric en-dash ranges are legitimate; the rule bans en dashes between words.
# Built from char codes so the file's own encoding can never break the check.
$emChar = [char]0x2014
$enChar = [char]0x2013
$emdash = ([regex]::Matches($raw, [regex]::Escape([string]$emChar))).Count
$endash = ([regex]::Matches($raw, [regex]::Escape([string]$enChar))).Count
$numericRangePattern = '(?<=\d)\s*\u2013\s*(?=[+-]?\d)'
$numericRanges = ([regex]::Matches($raw, $numericRangePattern)).Count
$proseEndash = $endash - $numericRanges
$dblHyphen = ([regex]::Matches($raw, ' -- ')).Count
$dashLines = @()
for ($i = 0; $i -lt $lines.Count; $i++) {
  $dashProbe = $lines[$i] -replace $numericRangePattern, ''
  if ($dashProbe.Contains($emChar) -or $dashProbe.Contains($enChar) -or $dashProbe.Contains(' -- ')) {
    $dashLines += ($i + 1)
  }
}
$dashTotal = $emdash + $proseEndash + $dblHyphen
$inlineHdr = ([regex]::Matches($raw, '(?m)^\s*[-*]\s+\*\*[^*]+:\*\*')).Count
$connOpen = ([regex]::Matches($body, '(?m)^\s*(Additionally|Moreover|Furthermore|In addition),')).Count
$titleCase = @()
foreach ($m in [regex]::Matches($raw, '(?m)^#{2,6}\s+(.+)$')) {
  $h = $m.Groups[1].Value.Trim()
  $bare = $h -replace '^\s*\d+(\.\d+)*[.)]?\s+', ''
  $words = $bare -split '\s+' | Select-Object -Skip 1
  $caps = $words | Where-Object { $_ -cmatch '^[A-Z]' -and $_.Length -gt 3 }
  if ($words.Count -ge 2 -and $caps.Count -ge ($words.Count - 1)) { $titleCase += $h }
}
"  curly quotes         : {0}" -f $curly | Write-Host
$dashFlag = { param($n) if ($n -gt 0) { "  <-- FLAG: inspect prose dash use within edit authority" } else { "" } }
"  em-dashes (U+2014)   : {0}{1}" -f $emdash, (& $dashFlag $emdash) | Write-Host
"  prose en-dashes      : {0}{1}" -f $proseEndash, (& $dashFlag $proseEndash) | Write-Host
"  numeric en-dash ranges: {0} (permitted; not prose dash flags)" -f $numericRanges | Write-Host
"  ' -- ' as a dash     : {0}{1}" -f $dblHyphen, (& $dashFlag $dblHyphen) | Write-Host
if ($dashTotal -gt 0) {
  $shown = ($dashLines | Select-Object -First 15) -join ', '
  $more = if ($dashLines.Count -gt 15) { ", ... ($($dashLines.Count) lines in all)" } else { "" }
  Write-Host "  DASH FLAGS           : $dashTotal dash(es) on line(s) $shown$more"
} else {
  Write-Host "  dash flags           : none"
}
"  inline-header bullets: {0}  (- **Thing:** ... is the most recognisable AI shape)" -f $inlineHdr | Write-Host
"  connective openers   : {0}" -f $connOpen | Write-Host
if ($titleCase) {
  Write-Host "  title-case headings  : $($titleCase.Count)"
  $titleCase | ForEach-Object { Write-Host "      $_" }
} else {
  Write-Host "  title-case headings  : 0"
}

# Superscript tells. A caret is spreadsheet syntax, not notation, and a baseline
# digit reads as a different number - "12 m3" is twelve-m-three, not a volume.
# Both survive a read-through, because the eye takes the meaning and skips the
# glyph. Added after a draft carried "2^25" and "12 m3" through four vetter
# passes and the student caught them in Word, after export.
$caretExp = [regex]::Matches($body, '(?<=[\w)])\^-?\d')
$baseUnit = [regex]::Matches($body, '(?i)(?:\d[\d,.]*\s?|\bper\s|\bsq\s|\bcu\s)(?:k|c|m)?m[23]\b')
$unitSpaced = ([regex]::Matches($body, '(?i)\b\d[\d,.]*\s(?:kg|km|cm|mm|m[23\u00b2\u00b3]?|t)\b')).Count
$unitClosed = ([regex]::Matches($body, '(?i)\b\d[\d,.]*(?:kg|km|cm|mm|m[23\u00b2\u00b3]?|t)\b')).Count
"  caret exponents      : {0}  (2^25 must be a superscript 25; write it Unicode in the .md)" -f $caretExp.Count | Write-Host
foreach ($m in $caretExp) { Write-Host "      $($m.Value)" }
"  baseline unit powers : {0}  (m3/m2 on the baseline must be a superscript)" -f $baseUnit.Count | Write-Host
foreach ($m in ($baseUnit | Select-Object -First 10)) { Write-Host "      $($m.Value.Trim())" }
$mixed = if ($unitSpaced -gt 0 -and $unitClosed -gt 0) { "  <-- MIXED, pick one and apply it everywhere" } else { "" }
"  unit spacing         : {0} spaced, {1} closed up{2}" -f $unitSpaced, $unitClosed, $mixed | Write-Host

Write-Host ""
Write-Host "=== 8. COLON REVEALS (HEURISTIC WARNINGS) ==="
# A noun phrase, a colon, then a lowercase dramatic reveal. Greppable because the
# shape is fixed. Noisy because a quote introduction and a list introduction look
# identical to a regex - so this reports and the vetter dismisses the innocent ones.
# Four of these once survived every agent in the pipeline, which is the
# whole argument for grepping a shape the eye reads straight past.
$colonHits = 0
$inBlock = $false
for ($i = 0; $i -lt $lines.Count; $i++) {
  $ln = $lines[$i]
  # Placeholder blocks are scaffolding the student deletes; their Shows:/Action:/
  # Source: labels are the exact shape this check hunts, and all of them innocent.
  if ($ln -match '^\s*<<<\s*IMAGE PLACEHOLDER') { $inBlock = $true; continue }
  if ($ln -match '^\s*<<<\s*END PLACEHOLDER') { $inBlock = $false; continue }
  if ($inBlock) { continue }
  if ($ln -match '^\s*([-*>]|\d+[.)])\s') { continue }   # lists, block quotes
  if ($ln -match '^\s*(#|<<<|\||!\[)') { continue }      # headings, markers, tables, images
  foreach ($m in [regex]::Matches($ln, '(?<=[A-Za-z]):\s+(?=[a-z])')) {
    $after = $ln.Substring($m.Index + $m.Length)
    if ($after -match ',\s*(and|or)\s') { continue }      # "X: a, b and c" is a list
    if (([regex]::Matches($after, ',')).Count -ge 2) { continue }
    $start = [math]::Max(0, $m.Index - 45)
    $snip = $ln.Substring($start, [math]::Min(105, $ln.Length - $start))
    "  line {0,4}: ...{1}" -f ($i + 1), $snip | Write-Host
    $colonHits++
  }
}
if ($colonHits -eq 0) {
  Write-Host "  none"
} else {
  Write-Host "  $colonHits candidate(s): dismiss quote and list intros, rewrite the rest"
}
