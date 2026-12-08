# Health check for the study workspace.
# Run from anywhere:  pwsh -File .claude/scripts/check-workspace.ps1
# Works on Windows and Mac (paths accept / and \).
# Prints OK / WARN / FAIL lines. Exit code 1 if anything FAILs.
# It only reads. It never changes or deletes a file.

$root = Split-Path (Split-Path $PSScriptRoot)
$script:fails = 0
$script:warns = 0
function Fail($m) { Write-Host "FAIL  $m"; $script:fails++ }
function Warn($m) { Write-Host "WARN  $m"; $script:warns++ }
function Ok($m)   { Write-Host "OK    $m" }

# 0. The student profile every role reads for name, university, referencing style and notes.
if (-not (Test-Path -LiteralPath (Join-Path $root '.claude/student-profile.md'))) {
    Fail '.claude/student-profile.md is missing. Every role reads it; re-run setup or recreate it.'
} else { Ok '.claude/student-profile.md exists.' }

# 1. Role models: every role file matches the table in CLAUDE.md, and is opus or sonnet.
$table = @{}
foreach ($line in Get-Content (Join-Path $root 'CLAUDE.md')) {
    if ($line -match '^\|\s*([a-z][a-z\-]*)\s*\|\s*(Opus|Sonnet)\s*\|') { $table[$Matches[1]] = $Matches[2].ToLower() }
}
$agents = @(Get-ChildItem (Join-Path $root '.claude/agents') -Filter *.md -ErrorAction SilentlyContinue)
$before = $script:fails
foreach ($a in $agents) {
    $name = $a.BaseName
    $text = Get-Content $a.FullName -Raw
    $model = if ($text -match '(?m)^model:\s*(\S+)') { $Matches[1] } else { '' }
    $effort = if ($text -match '(?m)^effort:\s*(\S+)') { $Matches[1] } else { '' }
    if ($effort -notin 'medium', 'high') { Fail "$name has effort '$effort'. Use medium or high (see Token rules in CLAUDE.md)." }
    if ($model -notin 'opus', 'sonnet') { Fail "$name has model '$model'. Use the alias opus or sonnet, never a version number or haiku." }
    elseif (-not $table.ContainsKey($name)) { Fail "$name has no row in the CLAUDE.md role table." }
    elseif ($table[$name] -ne $model) { Fail "$name runs on $model but the CLAUDE.md table says $($table[$name])." }
}
foreach ($r in $table.Keys) {
    if ($r -ne 'lead' -and $r -notin $agents.BaseName) { Fail "CLAUDE.md lists role '$r' but .claude/agents/$r.md does not exist." }
}
if ($script:fails -eq $before) { Ok "$($agents.Count) role files match the CLAUDE.md model table and each sets an effort level." }

# 2. Dead paths: every workspace path named in a rule file exists (or sits under _archive).
$ruleFiles = @('CLAUDE.md', 'AGENTS.md', 'Workflow.md', 'HOW-TO-USE.md') | ForEach-Object { Join-Path $root $_ }
$ruleFiles += @(Get-ChildItem (Join-Path $root '.claude') -Filter *.md -ErrorAction SilentlyContinue).FullName
$ruleFiles += $agents.FullName
$ruleFiles += @(Get-ChildItem (Join-Path $root '.claude/skills') -Recurse -Filter SKILL.md -ErrorAction SilentlyContinue).FullName
$ruleFiles += @(Get-ChildItem (Join-Path $root 'Templates') -Filter *.md -ErrorAction SilentlyContinue).FullName
$ruleFiles += 'Modules/Modules Folder Guide.md', 'Templates/Brief Reader.md', 'Templates/Note Maker.md' | ForEach-Object { Join-Path $root $_ }
$ruleFiles = @($ruleFiles | Select-Object -Unique)
$tops = '\.claude|Modules|My Writing|Templates'
# Paths that appear later, once the student adds them or a script builds them.
$laterPaths = '^\.claude/corpus|^\.claude/backups|^My Writing/voice-spec\.md|^Templates/Cover Page Sample|^Templates/.*style guide'
function Test-WorkspacePath($p) {
    $p = $p.TrimEnd('.', ',', ';', ':', ')') -replace '\\', '/'
    if ($p -match '[<>*{]|\.\.\.|_archive|ABC1001') { return $true }    # a placeholder, the ABC1001 example module or a future archive folder
    if ($p -match $laterPaths) { return $true }                           # built or added later
    if (Test-Path -LiteralPath (Join-Path $root $p)) { return $true }
    $archived = $p -replace '^Modules/', 'Modules/_archive/'              # an archived module keeps its inner layout
    return (($archived -ne $p) -and (Test-Path -LiteralPath (Join-Path $root $archived)))
}
$before = $script:fails
foreach ($f in $ruleFiles | Where-Object { $_ -and (Test-Path -LiteralPath $_) }) {
    $text = Get-Content -LiteralPath $f -Raw
    $found = @()
    foreach ($m in [regex]::Matches($text, '`([^`\r\n]+)`')) {
        $s = $m.Groups[1].Value
        if ($s -match "^($tops)[/\\]") { $found += $s }                                       # the whole string is a path
        else { $found += [regex]::Matches($s, '\.claude[/\\][\w\-./\\]+') | ForEach-Object Value } # a path inside a command
    }
    foreach ($m in [regex]::Matches($text, '\]\(([^)#]+)\)')) {
        $s = [uri]::UnescapeDataString($m.Groups[1].Value)
        if ($s -notmatch '^[a-z]+:') { $found += $s }                                      # skip web links
    }
    foreach ($p in $found | Sort-Object -Unique) {
        if (-not (Test-WorkspacePath $p)) { Fail "$(Split-Path $f -Leaf) names a path that does not exist: $p" }
    }
}
if ($script:fails -eq $before) { Ok "Every path named in $($ruleFiles.Count) rule files exists." }

# 3. Junk: leftovers that should never sit in the workspace.
$all = Get-ChildItem -LiteralPath $root -Recurse -Force -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -notmatch '[\\/](\.obsidian|\.git|backups|_archive)([\\/]|$)' }
$before = $script:fails + $script:warns
foreach ($i in $all) {
    $rel = $i.FullName.Substring($root.Length + 1)
    if ($i.PSIsContainer) {
        if ($i.Name -in 'node_modules', '__pycache__', 'outputs') { Fail "Junk folder: $rel" }
        elseif (-not (Get-ChildItem -LiteralPath $i.FullName -Force | Select-Object -First 1)) { Warn "Empty folder: $rel" }
    }
    elseif ($i.Name -like '~$*' -or $i.Name -in 'desktop.ini', 'Thumbs.db', '.DS_Store' -or $i.Extension -in '.tmp', '.bak' -or $i.Name -match 'BACKUP') {
        Fail "Junk file: $rel (an Office file starting with ~$ only means the document is open; close it)"
    }
}
$allowedRoot = '.claude', '.obsidian', '.git', '.gitignore', 'Modules', 'My Writing', 'Templates',
               'AGENTS.md', 'CLAUDE.md', 'HOW-TO-USE.md', 'Tracker.md', 'Workflow.md'
foreach ($i in Get-ChildItem -LiteralPath $root -Force) {
    if ($i.Name -notin $allowedRoot) { Warn "Unexpected item in the workspace root: $($i.Name)" }
}
if ($script:fails + $script:warns -eq $before) { Ok 'No junk files, junk folders, empty folders or stray root items.' }

# 4. Tools the scripts and roles depend on.
$pyFound = $false
foreach ($t in 'py', 'python3', 'python') {
    if (Get-Command $t -ErrorAction SilentlyContinue) { Ok "Python found as '$t'."; $pyFound = $true; break }
}
if (-not $pyFound) { Fail 'Python is not installed or not on PATH (looked for py, python3, python).' }
if (Get-Command git -ErrorAction SilentlyContinue) { Ok 'git is installed.' }
else { Warn 'git is not installed or not on PATH. It is only used for word-by-word diffs of your edits.' }

Write-Host ''
Write-Host "$($script:fails) FAIL, $($script:warns) WARN"
if ($script:fails) { exit 1 }
