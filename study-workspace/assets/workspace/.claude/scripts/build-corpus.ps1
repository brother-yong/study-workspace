# Build module-specific terminology screening aids from saved Markdown notes.
# Original decks are not extracted or verified by this script.
# Eligible sources: each Modules/<full module>/ folder, scanned recursively (its Module Expert
# file, Notes/ and Slides/), EXCLUDING its Briefs/ and Assignment/ subfolders.
# Highlights are the primary term signal; headings are a weaker fallback.
# Rebuild every run so note edits and deletions cannot leave stale terms.
# -Force remains accepted for compatibility; every run already rebuilds.
# Paths work with / and \ separators, on Windows or Mac.
# Usage: pwsh -File .claude/scripts/build-corpus.ps1 [-Force]
# Example result: .claude/corpus/ABC1001 - Example Module-terms.txt

param([switch]$Force)

$ErrorActionPreference = 'Stop'
$root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$modulesDir = Join-Path $root 'Modules'
$corpusDir = Join-Path $root '.claude/corpus'
$utf8 = [System.Text.UTF8Encoding]::new($false)

if (-not (Test-Path -LiteralPath $modulesDir -PathType Container)) {
  throw "Modules folder not found: $modulesDir"
}
New-Item -ItemType Directory -Force -Path $corpusDir | Out-Null

# Indexes, instructions and workflow artifacts are not study-note evidence.
$adminName = '(?i)(module expert|lecture notes|folder guide|note maker|how[- ]to|^workflow(?:\.|$)|^claude(?:\.|$)|^memory(?:\.|$)|^(?:readme|index|readiness)(?:\.|$)|-(?:changes|handoff|fact-check|plan|brief|readiness)(?:\.|$))'
$excludedDirectory = '(?i)^(?:_archive|archive(?:[-_].*)?|backups?|attachments)$'

$moduleFolders = @(Get-ChildItem -LiteralPath $modulesDir -Directory |
  Where-Object { $_.Name -notin @('TEMPLATE', '_archive') -and -not $_.Name.StartsWith('.') } |
  Sort-Object Name)

foreach ($moduleFolder in $moduleFolders) {
  $module = $moduleFolder.Name
  $moduleCode = if ($module -match '^([A-Za-z]+\d+)') { $Matches[1] } else { $module }
  $outFile = Join-Path $corpusDir "$module-terms.txt"
  $manifestFile = Join-Path $corpusDir "$module-sources.json"

  # The module folder is the only source root. Its Briefs/ and Assignment/ subfolders are not study notes.
  $sourceRoots = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
  $null = $sourceRoots.Add($moduleFolder.FullName)

  $filePaths = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
  foreach ($sourceRoot in $sourceRoots) {
    foreach ($file in @(Get-ChildItem -LiteralPath $sourceRoot -Recurse -File -Filter '*.md')) {
      if ($file.Name -match $adminName) { continue }
      $relativeParts = $file.FullName.Substring($sourceRoot.Length).TrimStart('\', '/') -split '[\\/]'
      $directoryParts = @($relativeParts | Select-Object -SkipLast 1)
      if (@($directoryParts | Where-Object { $_.StartsWith('.') -or $_ -match $excludedDirectory }).Count -gt 0) {
        continue
      }
      if ($directoryParts.Count -gt 0 -and $directoryParts[0] -match '(?i)^(?:Briefs|Assignment)$') { continue }
      $null = $filePaths.Add($file.FullName)
    }
  }

  $terms = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
  $sourceRecords = [System.Collections.Generic.List[object]]::new()
  $highlightCount = 0
  $headingCount = 0

  foreach ($filePath in @($filePaths | Sort-Object)) {
    $noteText = Get-Content -LiteralPath $filePath -Raw -Encoding UTF8
    if ($null -eq $noteText) { $noteText = '' }
    $highlights = [regex]::Matches($noteText, '==([^=\r\n]+)==')
    $headings = [regex]::Matches($noteText, '(?m)^#{1,6}\s+(.+)$')
    foreach ($termMatch in $highlights) { $null = $terms.Add($termMatch.Groups[1].Value) }
    foreach ($termMatch in $headings) { $null = $terms.Add($termMatch.Groups[1].Value) }
    $highlightCount += $highlights.Count
    $headingCount += $headings.Count
    $sourceRecords.Add([pscustomobject]@{
      path = $filePath.Substring($root.Length).TrimStart('\', '/').Replace('\', '/')
      sha256 = (Get-FileHash -LiteralPath $filePath -Algorithm SHA256).Hash
      highlights = $highlights.Count
      headings = $headings.Count
    })
  }

  # Ordinary bold emphasis is deliberately excluded.
  $clean = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
  foreach ($term in $terms) {
    foreach ($part in ($term -split '[()/,;:]|\bvs\b|\band\b|\bor\b')) {
      $cleanPart = ($part -replace '[*_`>#\[\]]', '' -replace '^\s*\d+[\.\)-]?\s*', '').Trim().ToLowerInvariant()
      $cleanPart = $cleanPart -replace '\s+', ' '
      if ($cleanPart.Length -ge 3 -and $cleanPart -match '[a-z]') { $null = $clean.Add($cleanPart) }
    }
  }

  $sorted = @($clean | Sort-Object)
  [System.IO.File]::WriteAllLines($outFile, [string[]]$sorted, $utf8)
  $manifest = [ordered]@{
    module = $module
    generated_at = [DateTimeOffset]::Now.ToString('o')
    provenance = 'Saved Markdown notes only; original deck content is not verified by this build.'
    purpose = 'Module-specific terminology screening aid; not a source citation or proof of taught content.'
    source_roots = @($sourceRoots | Sort-Object | ForEach-Object { $_.Substring($root.Length).TrimStart('\', '/').Replace('\', '/') })
    files = @($sourceRecords)
    highlights = $highlightCount
    headings = $headingCount
    term_count = $sorted.Count
  }
  [System.IO.File]::WriteAllText($manifestFile, ($manifest | ConvertTo-Json -Depth 6), $utf8)
  Write-Host "$module : $($filePaths.Count) note files, $highlightCount highlights, $headingCount headings, $($sorted.Count) terms -> $(Split-Path $outFile -Leaf)"
  if ($highlightCount -eq 0) { Write-Host '  No highlighted terms: headings provide a weaker screening signal.' }
}

Write-Host 'Corpora are notes-derived and module-specific; use source proof for taught-content and citation claims.'
