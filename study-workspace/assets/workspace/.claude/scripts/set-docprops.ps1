<#
.SYNOPSIS
  Stamp the author on generated Office files, so they do not submit as "python-docx" or "openpyxl".

.DESCRIPTION
  python-docx, openpyxl and python-pptx each write their own name into docProps/core.xml.
  Word and Excel show that as the Author under File > Info, and Windows Explorer shows it under
  Properties > Details. Run this on any .docx, .xlsx or .pptx this workspace generates.

  Only docProps/core.xml is touched: dc:creator, cp:lastModifiedBy, dc:description, and dc:title
  when -Title is given. Nothing else in the package is rewritten.

.EXAMPLE
  pwsh -File .claude/scripts/set-docprops.ps1 "Modules/ABC1001 - Example Module/Assignment/A1/report.docx" -Author "Confirmed Student Name"

.EXAMPLE
  pwsh -File .claude/scripts/set-docprops.ps1 *.docx, *.xlsx -Author "Jane Example"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0, ValueFromRemainingArguments)]
    [string[]] $Path,

    [string] $Author,

    [string] $Title
)

if ([string]::IsNullOrWhiteSpace($Author)) {
    [Console]::Error.WriteLine('Author is required. Supply -Author with the confirmed individual or group author; no identity default is used.')
    exit 2
}

Add-Type -AssemblyName System.IO.Compression.FileSystem

function Set-Tag {
    param([string] $Xml, [string] $Tag, [string] $Value)
    $safe = [System.Security.SecurityElement]::Escape($Value)
    if ($Xml -match "<$Tag(\s[^>]*)?/>") {
        # self-closing, e.g. <dc:description/>
        return $Xml -replace "<$Tag(\s[^>]*)?/>", "<$Tag>$safe</$Tag>"
    }
    if ($Xml -match "<$Tag(\s[^>]*)?>.*?</$Tag>") {
        return $Xml -replace "<$Tag(\s[^>]*)?>.*?</$Tag>", "<$Tag>$safe</$Tag>"
    }
    return $Xml   # tag absent: leave the package alone rather than guess where it belongs
}

$failed = $false

foreach ($item in (Get-ChildItem -Path $Path -File -ErrorAction Stop)) {

    if ($item.Extension -notin '.docx', '.xlsx', '.xlsm', '.pptx') {
        Write-Warning "$($item.Name): not an Office package, skipped"
        continue
    }

    # a ~$ owner file means Word or Excel still has it open; writing now loses to their next save.
    # Excel names it ~$<full name>; Word drops the first two characters of the base name.
    $locks = @("~`$$($item.Name)", "~`$$($item.Name.Substring([Math]::Min(2, $item.Name.Length)))")
    $locked = $locks | Where-Object { Test-Path -LiteralPath (Join-Path $item.DirectoryName $_) -PathType Leaf }
    if ($locked) {
        Write-Warning "$($item.Name): open in Office. Close it and re-run."
        $failed = $true
        continue
    }

    $zip = $null
    try {
        $zip = [System.IO.Compression.ZipFile]::Open($item.FullName, 'Update')
        $entry = $zip.GetEntry('docProps/core.xml')
        if (-not $entry) {
            Write-Warning "$($item.Name): no docProps/core.xml, skipped"
            $failed = $true
            continue
        }

        $reader = New-Object System.IO.StreamReader($entry.Open())
        $xml = $reader.ReadToEnd()
        $reader.Close()

        $before = $xml
        $xml = Set-Tag $xml 'dc:creator'        $Author
        $xml = Set-Tag $xml 'cp:lastModifiedBy' $Author
        $xml = Set-Tag $xml 'dc:description'    ''
        if ($Title) { $xml = Set-Tag $xml 'dc:title' $Title }

        if ($xml -ceq $before) {
            Write-Host "$($item.Name): already correct"
            continue
        }

        $stream = $entry.Open()
        $stream.SetLength(0)
        $writer = New-Object System.IO.StreamWriter($stream, (New-Object System.Text.UTF8Encoding($false)))
        $writer.Write($xml)
        $writer.Flush()
        $writer.Close()

        Write-Host "$($item.Name): author set to '$Author'"
    }
    catch [System.IO.IOException] {
        Write-Warning "$($item.Name): locked by another process. Close it in Office and re-run."
        $failed = $true
    }
    catch {
        Write-Warning "$($item.Name): $($_.Exception.Message)"
        $failed = $true
    }
    finally {
        if ($zip) { $zip.Dispose() }
    }
}

if ($failed) { exit 1 }
