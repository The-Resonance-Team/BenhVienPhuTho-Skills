<#
.SYNOPSIS
Read a legacy .doc (Word 97-2003 binary) file and print its content as Markdown.

.DESCRIPTION
Opens the file via Word COM (Word.Application -> Documents.Open). Word reads
the binary .doc natively in memory — there is no conversion step. Paragraphs
are printed as plain lines, tables as Markdown tables (first row = header).
The source file is opened read-only and never modified.

Requires Windows with MS Word desktop installed. If Word is missing, run
setup.ps1 (it installs Word-only via the Office Deployment Tool).

.PARAMETER Path
Path to the .doc file to read.

.EXAMPLE
powershell -NoProfile -ExecutionPolicy Bypass -File read-doc.ps1 -Path "C:\ho-so\QD-phe-duyet.doc"
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$Path
)

$ErrorActionPreference = "Stop"

# Keep Vietnamese diacritics intact when the agent captures stdout.
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }

if (-not (Test-Path -LiteralPath $Path)) {
    Write-Error "File not found: $Path"
    exit 1
}

# Normalize one piece of cell/paragraph text so it cannot break a Markdown table row.
function ConvertTo-MdCell {
    param([string]$Text)
    $Text = $Text -replace "[\r\a]", " "   # paragraph mark / cell-end marker
    $Text = $Text -replace "`n", " "
    $Text = $Text -replace "\|", "\|"
    return $Text.Trim()
}

# Render one Word table as Markdown rows (first row = header).
function ConvertTo-MdTable {
    param($Table)
    $rows = @()
    $cols = $Table.Columns.Count
    foreach ($row in $Table.Rows) {
        $cells = @()
        foreach ($cell in $row.Cells) {
            $cells += (ConvertTo-MdCell $cell.Range.Text)
        }
        while ($cells.Count -lt $cols) { $cells += "" }
        $rows += "| " + ($cells -join " | ") + " |"
    }
    return , $rows
}

$word = $null
$doc = $null
try {
    $word = New-Object -ComObject Word.Application
    $word.Visible = $false
    $word.DisplayAlerts = 0   # wdAlertsNone

    # Open(FileName, ConfirmConversions=$false, ReadOnly=$true, AddToRecentFiles=$false)
    $doc = $word.Documents.Open($Path, $false, $true, $false)

    # Walk the main text story in document order: emit each table the first
    # time one of its cell paragraphs is reached, paragraphs elsewhere.
    $lines = New-Object System.Collections.Generic.List[string]
    $story = $doc.StoryRanges.Item(1)   # wdMainTextStory
    $currentTableStart = $null

    foreach ($para in $story.Paragraphs) {
        $rng = $para.Range
        if ($rng.Information(12)) {     # wdWithInTable
            $tbl = $rng.Tables.Item(1)
            $tblStart = $tbl.Range.Start
            if ($null -eq $currentTableStart -or $tblStart -ne $currentTableStart) {
                foreach ($mdRow in (ConvertTo-MdTable $tbl)) { $lines.Add($mdRow) }
                $lines.Add("")
                $currentTableStart = $tblStart
            }
        } else {
            $currentTableStart = $null
            $text = ConvertTo-MdCell $rng.Text
            if ($text -ne "") { $lines.Add($text) }
        }
    }

    $lines -join "`n"
}
catch {
    Write-Error "Failed to read .doc via Word COM: $_"
    exit 1
}
finally {
    if ($doc) { $doc.Close($false) }    # wdDoNotSaveChanges
    if ($word) { $word.Quit() }
    if ($doc)  { [void][System.Runtime.InteropServices.Marshal]::ReleaseComObject($doc) }
    if ($word) { [void][System.Runtime.InteropServices.Marshal]::ReleaseComObject($word) }
}
