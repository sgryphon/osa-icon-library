#!/usr/bin/env pwsh

<# .SYNOPSIS
  Extracts icons SVGs from the Open Security Architecture icon library page.

.NOTES
  Page is here https://www.opensecurityarchitecture.org/foundations/icons/

  The page has been downloaded to the source/ folder.

  Default output is to the /out folder.

  Icons are licenced CC BY-SA 4.0

  © 2008-2026 Open Security Architecture. Content licensed under CC BY-SA 4.0.
.EXAMPLE

   $VerbosePreference = 'Continue'
   ./export-svgs.ps1 'source/Icon Library _ Open Security Architecture.html'
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$InputHtmlPath,
    [string]$OutFolderPath = "out"
)

$outDir = Join-Path (Get-Location) $OutFolderPath
New-Item -ItemType Directory -Path $outDir -Force | Out-Null

$html = Get-Content -Raw -Path $InputHtmlPath

# Match each outer card div that contains an SVG and two paragraphs.
$cardPattern = '(?s)<div\s+class="group border border-slate-200.*?</svg>\s*</div>\s*<p\b.*?</p>\s*<p\b.*?</p>\s*</div>'

$cards = [regex]::Matches($html, $cardPattern)

$count = 0

foreach ($card in $cards) {
    $block = $card.Value

    $svgMatch = [regex]::Match($block, '(?s)<svg\b.*?</svg>')
    if (-not $svgMatch.Success) {
        continue
    }

    $pMatches = [regex]::Matches($block, '(?s)<p\b[^>]*>(.*?)</p>')
    if ($pMatches.Count -lt 2) {
        continue
    }

    # Second paragraph is the filename base.
    $name = $pMatches[1].Groups[1].Value.Trim()

    # Decode HTML entities, then make filename safe.
    $name = [System.Net.WebUtility]::HtmlDecode($name)
    $name = $name -replace '[^\w.-]+', '_'
    $name = $name.Trim('_')

    if ([string]::IsNullOrWhiteSpace($name)) {
        continue
    }

    $svg = $svgMatch.Value.Trim()
    $filePath = Join-Path $outDir "$name.svg"

    Set-Content -Path $filePath -Value $svg -Encoding UTF8
    $count++
}

Write-Verbose "Extracted $count SVG file(s) to $outDir"
