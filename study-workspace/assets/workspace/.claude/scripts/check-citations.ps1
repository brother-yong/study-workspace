<#
.SYNOPSIS
  Mechanical author-date (Harvard-type) citation checks on a saved draft.

.DESCRIPTION
  LIMITED TO AUTHOR-DATE STYLES. This script assumes in-text citations written as author and year,
  for example (Smith 2020), with a reference list of "Family Name Initial (Year) ..." entries.
  It does not understand numeric styles such as IEEE or Vancouver. On a numeric style, treat its
  output as limited and check the numbering against the reference list by hand.

  Catches the countable errors only, the ones a regex can settle and a reader keeps missing:
  three-or-more-author citations written out in full instead of et al., serial commas before
  "and", in-text citations with no reference-list entry and entries never cited, full dates
  leaking into the body, and et al. used on a two-author source.

  It does NOT judge whether a source is real, whether it says what the draft claims, or whether
  the right template was used. That is the fact-checker's job. Rules live in
  .claude/citation-rules.md. The et al. and serial-comma checks follow the example author-date
  style there; if the brief or your style guide differs, its rules win over this script.

.EXAMPLE
  pwsh -File .claude/scripts/check-citations.ps1 "Modules/ABC1001 - Example Module/Assignment/A1/draft.md"

.NOTES
  Self-test: pwsh -File .claude/scripts/check-citations.ps1 -SelfTest
#>

[CmdletBinding(DefaultParameterSetName = 'Check')]
param(
    [Parameter(Mandatory = $true, Position = 0, ParameterSetName = 'Check')]
    [string]$Path,

    [Parameter(Mandatory = $true, ParameterSetName = 'SelfTest')]
    [switch]$SelfTest
)

$ErrorActionPreference = 'Stop'

$script:Months = 'January|February|March|April|May|June|July|August|September|October|November|December'
$script:Name   = "[\p{Lu}][\p{L}'’-]+"

function Get-CitationFindings {
    param([string[]]$Lines)

    $months = $script:Months
    $name   = $script:Name

    # Split body from reference list. Heading may be "# References", "## Reference List", etc.
    $refStart = -1
    for ($i = 0; $i -lt $Lines.Count; $i++) {
        if ($Lines[$i] -match '^#{1,6}\s*(?:(?:References|Reference list|Bibliography)\s*|REFERENCES TO MERGE(?:\s*[:\u2013\u2014-].*)?)$') { $refStart = $i; break }
    }
    if ($refStart -lt 0) {
        $body = @($Lines); $refs = @(); $refStart = $Lines.Count
    } else {
        $body = @(if ($refStart -eq 0) { @() } else { $Lines[0..($refStart - 1)] })
        $refEnd = $Lines.Count
        for ($j = $refStart + 1; $j -lt $Lines.Count; $j++) {
            if ($Lines[$j] -match '^#{1,6}\s+') { $refEnd = $j; break }
        }
        $refs = @(if ($refStart + 1 -ge $refEnd) { @() } else { $Lines[($refStart + 1)..($refEnd - 1)] })

    }

    $findings = [System.Collections.Generic.List[object]]::new()
    function Add-F {
        param($Severity, $Line, $Check, $Message)
        $findings.Add([pscustomobject]@{
            Severity = $Severity; Line = $Line; Check = $Check; Message = $Message
        })
    }

    # ------------------------------------------------------- A. et al. threshold (in-text)
    # Three or more family names joined by commas then "and", followed by a year.
    $threePlus = "(?<names>$name(?:,\s*$name)+\s*,?\s+and\s+$name)\s*\(?(?<year>(?:19|20)\d{2})"
    for ($i = 0; $i -lt $body.Count; $i++) {
        foreach ($m in [regex]::Matches($body[$i], $threePlus)) {
            $names = $m.Groups['names'].Value
            $first = ($names -split ',')[0].Trim()
            $yr    = $m.Groups['year'].Value
            Add-F 'ERROR' ($i + 1) 'et-al-threshold' `
                "In-text '$names $yr' spells out 3+ authors. This author-date style uses et al. from three: '$first et al. $yr'."
        }
    }

    # ------------------------------------------------------- B. serial comma before "and"
    for ($i = 0; $i -lt $body.Count; $i++) {
        foreach ($m in [regex]::Matches($body[$i], "$name,\s+$name,\s+and\s+$name")) {
            Add-F 'ERROR' ($i + 1) 'serial-comma' "'$($m.Value)' has a comma before 'and'. The example author-date style takes none."
        }
    }
    for ($i = 0; $i -lt $refs.Count; $i++) {
        foreach ($m in [regex]::Matches($refs[$i], "$name\s+[A-Z]{1,3},.*?,\s+and\s+$name\s+[A-Z]{1,3}")) {
            Add-F 'ERROR' ($refStart + $i + 2) 'serial-comma' "Reference entry has a comma before 'and': '$($m.Value)'."
        }
    }

    # ------------------------------------------------------- C. full date in the body
    for ($i = 0; $i -lt $body.Count; $i++) {
        foreach ($m in [regex]::Matches($body[$i], "\([^)]*\b\d{1,2}\s+($months)\s+(?:19|20)\d{2}[^)]*\)")) {
            Add-F 'ERROR' ($i + 1) 'date-form' `
                "In-text citation carries a full date: '$($m.Value)'. The body takes author + year; the full date belongs in the reference-list entry only."
        }
    }

    # ------------------------------------------------------- D. supported reference identities
    # Match complete author identities and exact year suffixes. This is deliberately
    # a small recogniser, not a claim that every Harvard variation can be parsed.
    function Normalize-Author([string]$Value) {
        return (($Value -replace '[*_]', '' -replace "['’]s$", '' -replace ',\s*and\s+', ' and ' -replace '\s+', ' ').Trim()).ToLowerInvariant()
    }
    $yearPattern = '(?:(?:19|20)\d{2}|n\.d\.)(?:-?[a-z])?'
    $entries = @()
    for ($i = 0; $i -lt $refs.Count; $i++) {
        $line = ($refs[$i].Trim() -replace '^[-*]\s+', '')
        if (-not $line -or $line -match '^#') { continue }
        $my = [regex]::Match($line, "\((?:\d{1,2}\s+(?:$months)\s+)?(?<year>$yearPattern)\)")
        if (-not $my.Success) {
            Add-F 'REVIEW' ($refStart + $i + 2) 'unsupported-entry' 'Cannot identify an author lead and parenthesised year on this line. Inspect the entry or join its wrapped lines before checking.'
            continue
        }
        $head = ($line.Substring(0, $my.Index) -replace '\s*\((?:ed|eds)\)\s*$', '').Trim()
        if (-not $head) {
            Add-F 'REVIEW' ($refStart + $i + 2) 'unsupported-entry' 'Reference has no recognised author lead.'
            continue
        }
        $parts = @($head -split ',\s*|\s+and\s+' | Where-Object { $_.Trim() })
        $families = @()
        foreach ($part in $parts) {
            $person = [regex]::Match($part.Trim(), "^(?<family>[\p{L}][\p{L}'’-]*(?:\s+[\p{L}][\p{L}'’-]*)*)\s+[A-Z]{1,4}$")
            if (-not $person.Success) { $families = @(); break }
            $families += $person.Groups['family'].Value
        }
        $personal = $families.Count
        if ($personal -eq 1) { $author = $families[0] }
        elseif ($personal -eq 2) { $author = $families -join ' and ' }
        elseif ($personal -gt 2) { $author = ($families[0..($personal - 2)] -join ', ') + ' and ' + $families[-1] }
        else { $author = $head }
        $keys = @(Normalize-Author $author)
        if ($personal -eq 0) {
            # An abbreviation is recognised only when explicitly paired in the entry.
            $alias = [regex]::Match($head, '^(?<short>[\p{L}][\p{L}\d.&-]*)\s+\((?<full>[^()]+)\)$')
            if ($alias.Success) {
                $keys += Normalize-Author $alias.Groups['short'].Value
                $keys += Normalize-Author $alias.Groups['full'].Value
            }
        }
        $first = if ($personal -gt 0) { Normalize-Author $families[0] } else { $null }
        $entries += [pscustomobject]@{
            Author = $author; Keys = $keys; First = $first
            Sort = (Normalize-Author $head) -replace '^the\s+', ''
            Year = $my.Groups['year'].Value
            Authors = $personal; Line = $refStart + $i + 2; Cited = $false
        }
    }

    $seen = @{}
    function Check-Citation([string]$Author, [string]$Year, [int]$Line) {
        $key = Normalize-Author $Author
        $label = "$Author $Year"
        if ($seen.ContainsKey($label)) { return }
        $seen[$label] = $true
        $etal = [regex]::Match($key, '^(?<first>.+?)\s+et\s+al\.?$')
        if ($etal.Success) {
            $hit = @($entries | Where-Object { $_.Year -eq $Year -and $_.First -eq $etal.Groups['first'].Value })
        } else {
            $hit = @($entries | Where-Object { $_.Year -eq $Year -and $key -in $_.Keys })
        }
        if ($hit.Count -gt 1) {
            Add-F 'REVIEW' $Line 'ambiguous-citation' "'$label' fits multiple entries. Add the required disambiguation and verify manually; no entry was marked cited."
        } elseif ($hit.Count -eq 1) {
            $hit[0].Cited = $true
            if ($etal.Success -and $hit[0].Authors -lt 3) {
                Add-F 'ERROR' $Line 'et-al-overused' "'$label' uses et al. but its entry lists $($hit[0].Authors) author(s). One or two authors are spelled out."
            }
        } else {
            Add-F 'REVIEW' $Line 'unmatched-in-text' "'$label' has no reference-list entry with that complete author identity and exact year suffix."
        }
    }

    for ($i = 0; $i -lt $body.Count; $i++) {
        foreach ($m in [regex]::Matches($body[$i], "\((?<inside>[^()]*?(?:$yearPattern)[^()]*)\)")) {
            foreach ($chunk in ($m.Groups['inside'].Value -split ';')) {
                # A narrative citation places its author immediately before (year).
                $bare = [regex]::Match($chunk.Trim(), "^(?<year>$yearPattern)(?:\s*,?\s*(?:pp?\.|para\.)\s*[\d-]+)?$")
                if ($bare.Success) {
                    $prefix = $body[$i].Substring(0, $m.Index)
                    $generic = [regex]::Match($prefix, "(?<author>$name(?:\s+(?:(?:and|&)\s+)?$name)*(?:\s+et\s+al\.?)?)(?:['’]s)?\s*$")
                    $author = if ($generic.Success) { $generic.Groups['author'].Value -replace '^(?:As|See|Both)\s+', '' } else { '' }
                    # Full organisations can contain lowercase words not covered by $name.
                    # Do not accept a shorter identity at the end of a different capitalised
                    # author or a two-author expression (Smith and Brown is not Brown).
                    $labels = @($entries | ForEach-Object {
                        $_.Keys
                        if ($_.First) { $_.First + ' et al.'; $_.First + ' et al' }
                    } | Sort-Object -Unique | Sort-Object { $_.Length } -Descending)
                    foreach ($label in $labels) {
                        $tail = [regex]::Match($prefix, "(?i)(?<![\p{L}])(?<author>$([regex]::Escape($label)))(?:['’]s)?\s*$")
                        if (-not $tail.Success) { continue }
                        $before = $prefix.Substring(0, $tail.Index)
                        if ($before -match "(?:$name|and|&|,)\s+$" -and $before -notmatch '(?:^|[.!?]\s+)(?:As|See|Both)\s+$') { continue }
                        $author = $tail.Groups['author'].Value
                        break
                    }
                    if ($author) { Check-Citation $author $bare.Groups['year'].Value ($i + 1) }
                    else { Add-F 'REVIEW' ($i + 1) 'unsupported-citation' "Cannot identify the author immediately before '$($m.Value)'." }
                    continue
                }
                $cite = [regex]::Match($chunk.Trim(), "^(?<author>.+?)\s+(?:\d{1,2}\s+(?:$months)\s+)?(?<year>$yearPattern)(?:\s*,?\s*(?:pp?\.|para\.)\s*[\d-]+)?$")
                if ($cite.Success -and $cite.Groups['author'].Value -notmatch $yearPattern) {
                    $author = $cite.Groups['author'].Value -replace '^(?i:see(?: also)?|e\.g\.,?)\s+', ''
                    Check-Citation $author $cite.Groups['year'].Value ($i + 1)
                } else {
                    Add-F 'REVIEW' ($i + 1) 'unsupported-citation' "Cannot safely split author and year in '$chunk'. Inspect manually; no entry was marked cited."
                }
            }
        }
    }
    foreach ($e in ($entries | Where-Object { -not $_.Cited })) {
        Add-F 'REVIEW' $e.Line 'uncited-entry' "Reference entry '$($e.Author) $($e.Year)' has no supported, unambiguous citation in the body."
    }

    # ------------------------------------------------------- F. reference list alphabetical
    for ($i = 1; $i -lt $entries.Count; $i++) {
        if ([string]::Compare($entries[$i].Sort, $entries[$i - 1].Sort, $true) -lt 0) {
            Add-F 'ERROR' $entries[$i].Line 'alphabetical' `
                "'$($entries[$i].Sort)' sorts before '$($entries[$i-1].Sort)' but comes after it."
        }
    }

    return [pscustomobject]@{
        Findings = $findings
        Entries  = $entries
        Cited    = @($entries | Where-Object Cited).Count
    }
}

# ------------------------------------------------------------------------------- self-test
if ($SelfTest) {
    $fixture = @'
Body text here.

Three authors spelled out (Hillard, Keim and Schuler 2004) is wrong.
So is a serial comma (Locke, Qin, and Brause 2007).
Carrington et al. (2010) is right. Hills and Welford (2005) is right.
Jacobs et al. (2017) over-applies et al.
A full date in the body (Friedman 13 September 1970) is wrong.
Nobody cites Kuehn. And (Ghost 1999) has no entry.

# References

Carrington MJ, Neville BA and Whitwell GJ (2010) 'Article one', *Journal A*, 97(1):139-158.
Hillard AJ, Keim GD and Schuler D (2004) 'Article two', *Journal B*, 30(6):837-857.
Hills J and Welford R (2005) 'Article three', *Journal C*, 12(3):168-177.
Jacobs BW and Singhal VR (2017) 'Article four', *Journal D*, 49-51:52-66.
Kuehn RR (2000) 'Article five', *Journal E*, 30:10681-10703.
Friedman M (13 September 1970) 'Article six', *Example Magazine*.
Locke R, Qin F and Brause A (2007) 'Article seven', *Journal F*, 61(1):3-31.
'@ -split "`r?`n"

    $r = Get-CitationFindings -Lines $fixture
    $got = @($r.Findings | ForEach-Object { $_.Check }) | Sort-Object -Unique
    $want = @('alphabetical', 'date-form', 'et-al-overused', 'et-al-threshold',
              'serial-comma', 'uncited-entry', 'unmatched-in-text') | Sort-Object

    $missing = @($want | Where-Object { $_ -notin $got })
    $extra   = @($got  | Where-Object { $_ -notin $want })

    Write-Output "SELF-TEST"
    Write-Output "  fired:   $($got -join ', ')"
    if ($missing) { Write-Output "  MISSING: $($missing -join ', ')" }
    if ($extra)   { Write-Output "  EXTRA:   $($extra -join ', ')" }
    if ($missing -or $extra) { Write-Output '  FAIL'; exit 1 }
    # Regression fixtures test both findings and exact cited-entry counts.
    $cases = @(
        @{ Name = 'single reference'; Text = "Claim (Smith 2020).~# References~Smith J (2020) *Report*."; Checks = @(); Cited = 1 },
        @{ Name = 'wrong year suffix'; Text = "Claim (Smith 2020b).~# References~Smith J (2020a) *Report*."; Checks = @('uncited-entry','unmatched-in-text'); Cited = 0 },
        @{ Name = 'correct suffix distinguishes entries'; Text = "Claim (Smith 2020b).~# References~Smith J (2020a) *Alpha*.~Smith J (2020b) *Beta*."; Checks = @('uncited-entry'); Cited = 1 },
        @{ Name = 'two authors wrong second surname'; Text = "Smith and Brown (2020) argue this.~# References~Smith J and Jones K (2020) *Report*."; Checks = @('uncited-entry','unmatched-in-text'); Cited = 0 },
        @{ Name = 'two authors same first and year'; Text = "(Smith and Jones 2020; Smith and Brown 2020).~# References~Smith J and Brown K (2020) *Alpha*.~Smith J and Jones K (2020) *Beta*."; Checks = @(); Cited = 2 },
        @{ Name = 'organisation wrong full identity'; Text = "(World Banana Agency 2020).~# References~World Apple Agency (2020) *Report*."; Checks = @('uncited-entry','unmatched-in-text'); Cited = 0 },
        @{ Name = 'organisation full names'; Text = "World Apple Agency (2020) and (World Banana Agency 2020).~# References~World Apple Agency (2020) *Alpha*.~World Banana Agency (2020) *Beta*."; Checks = @(); Cited = 2 },
        @{ Name = 'organisation ampersand and explicit abbreviation'; Text = "WHO (2021) and (Research & Policy Centre 2016).~# References~Research & Policy Centre (2016) *Report*.~WHO (World Health Organization) (2021) *Report*."; Checks = @(); Cited = 2 },
        @{ Name = 'edited book and newspaper dates'; Text = "Meiner and Yeager (2019) and (Yeates 2021).~# References~Meiner S and Yeager JJ (eds) (2019) *Book*.~Yeates C (6 December 2021) 'News', *Paper*."; Checks = @(); Cited = 2 },
        @{ Name = 'Unicode name and undated suffix'; Text = "Wäscher (n.d.-a) explains it.~# References~Wäscher G (n.d.-a) *Report*."; Checks = @(); Cited = 1 },
        @{ Name = 'wrong undated suffix'; Text = "(Wäscher n.d.-b).~# References~Wäscher G (n.d.-a) *Report*."; Checks = @('uncited-entry','unmatched-in-text'); Cited = 0 },
        @{ Name = 'ambiguous et al'; Text = "Smith et al. (2020) argue this.~# References~Smith J, Brown K and White L (2020) *Alpha*.~Smith J, Jones K and Green L (2020) *Beta*."; Checks = @('ambiguous-citation','uncited-entry'); Cited = 0 },
        @{ Name = 'correct et al with suffixes'; Text = "(Smith et al. 2020a; Smith et al. 2020b).~# References~Smith J, Brown K and White L (2020a) *Alpha*.~Smith J, Jones K and Green L (2020b) *Beta*."; Checks = @(); Cited = 2 },
        @{ Name = 'fuller lead alphabetical order'; Text = "(World Zebra Agency 2020; World Apple Agency 2020).~# References~World Zebra Agency (2020) *Zebra*.~World Apple Agency (2020) *Apple*."; Checks = @('alphabetical'); Cited = 2 },
        @{ Name = 'orphan citation'; Text = "Ghost (1999) argues this."; Checks = @('unmatched-in-text'); Cited = 0 },
        @{ Name = 'orphan reference'; Text = "No citations.~# References~Smith J (2020) *Report*."; Checks = @('uncited-entry'); Cited = 0 },
        @{ Name = 'unsupported multiple years'; Text = "(Smith 2020, 2021).~# References~Smith J (2020) *Report*."; Checks = @('unsupported-citation','uncited-entry'); Cited = 0 },
        @{ Name = 'group merge heading'; Text = "Claim (Smith 2020).~## REFERENCES TO MERGE: delete this heading after the group compiles~Smith J (2020) *Report*."; Checks = @(); Cited = 1 },
        @{ Name = 'reference block stops at handoff'; Text = "Claim (Smith 2020).~## REFERENCES TO MERGE: delete this heading after the group compiles~Smith J (2020) *Report*.~## Handoff~Give this file to the compiler."; Checks = @(); Cited = 1 },
        @{ Name = 'known narrative discourse prefix'; Text = "As Smith (2020) explains it.~# References~Smith J (2020) *Report*."; Checks = @(); Cited = 1 },
        @{ Name = 'discourse prefix preserves full coauthor identity'; Text = "As Smith and Brown (2020) explain it.~# References~Smith J and Jones K (2020) *Report*."; Checks = @('uncited-entry','unmatched-in-text'); Cited = 0 }
    )
    foreach ($case in $cases) {
        $actual = Get-CitationFindings -Lines @($case.Text -split '~')
        $gotChecks = @($actual.Findings | ForEach-Object Check | Sort-Object -Unique)
        $wantChecks = @($case.Checks | Sort-Object)
        if (($gotChecks -join ',') -ne ($wantChecks -join ',') -or $actual.Cited -ne $case.Cited) {
            Write-Output "  FAIL: $($case.Name): checks=$($gotChecks -join ','), cited=$($actual.Cited)"
            foreach ($f in $actual.Findings) { Write-Output "    [$($f.Check)] $($f.Message)" }
            exit 1
        }
    }
    Write-Output "  PASS: baseline seven checks and $($cases.Count) attribution/format regression fixtures."

    exit 0
}

# ------------------------------------------------------------------------------- run
if (-not (Test-Path -LiteralPath $Path)) {
    Write-Error "No such file: $Path"
    exit 2
}

if ([System.IO.Path]::GetExtension($Path).ToLowerInvariant() -notin '.md', '.txt', '.markdown') {
    Write-Error 'Plaintext only. Extract PDF/Word content to .md or .txt first.'
    exit 2
}
$result   = Get-CitationFindings -Lines @(Get-Content -LiteralPath $Path -Encoding UTF8)
$findings = $result.Findings
$errors   = @($findings | Where-Object Severity -eq 'ERROR')
$reviews  = @($findings | Where-Object Severity -eq 'REVIEW')

Write-Output "CITATION CHECK: $(Split-Path $Path -Leaf)"
Write-Output "  $($result.Entries.Count) reference entries, $($result.Cited) of them cited in the body"
Write-Output "  $($errors.Count) errors, $($reviews.Count) to review"
Write-Output '  Scope: author-date styles only, for example (Smith 2020). A numeric style such as IEEE is not understood; check its numbering by hand.'
Write-Output ''

if ($findings.Count -eq 0) {
    Write-Output 'No mechanical citation findings in the supported formats.'
    Write-Output 'Limited form check only. Unrecognised citation forms may be missed; verify source reality and claim support separately.'
    exit 0
}

foreach ($group in 'ERROR', 'REVIEW') {
    $set = @($findings | Where-Object Severity -eq $group | Sort-Object Line)
    if ($set.Count -eq 0) { continue }
    Write-Output $group
    foreach ($f in $set) { Write-Output ("  line {0,-5} [{1}] {2}" -f $f.Line, $f.Check, $f.Message) }
    Write-Output ''
}

Write-Output 'REVIEW findings include ambiguity and unsupported formats; inspect each before treating the citation check as clear.'
Write-Output 'Form only. Whether a source is real and says what the draft claims is the fact-checker''s job.'
exit ([Math]::Min($errors.Count, 1))
