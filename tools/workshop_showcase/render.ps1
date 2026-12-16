param(
    [ValidateSet("all", "en", "tc")]
    [string]$Lang = "all",
    [string]$Card = "all"
)

$ErrorActionPreference = "Stop"

$edgePath = "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
if (-not (Test-Path $edgePath)) {
    throw "Microsoft Edge not found at $edgePath"
}

$root = $PSScriptRoot
$cardsJsonPath = Join-Path $root "cards.json"
$templatePath = Join-Path $root "template.html"
$outputDir = Join-Path $root "output"
$tmpHtmlPath = Join-Path $root ".render_tmp.html"

if (-not (Test-Path $outputDir)) {
    New-Item -ItemType Directory -Force -Path $outputDir | Out-Null
}

$cardsRaw = Get-Content -Path $cardsJsonPath -Raw -Encoding UTF8
$cardsObj = $cardsRaw | ConvertFrom-Json
$templateHtml = Get-Content -Path $templatePath -Raw -Encoding UTF8

# Inject live cards.json into a temporary HTML file so file:/// works with zero CORS issues
$pattern = '(?s)/\* __CARDS_JSON__ \*/.*?(?=\n    \(function renderCard\(\))'
$replacement = "/* __CARDS_JSON__ */ $cardsRaw;"
$builtHtml = [regex]::Replace($templateHtml, $pattern, $replacement, 1)
[System.IO.File]::WriteAllText($tmpHtmlPath, $builtHtml, [System.Text.UTF8Encoding]::new($false))

$langs = if ($Lang -eq "all") { @("en", "tc") } else { @($Lang) }
$cards = if ($Card -eq "all") { $cardsObj.cards } else { $cardsObj.cards | Where-Object { $_.id -eq $Card } }

if (-not $cards -or $cards.Count -eq 0) {
    throw "No matching cards found for filter '$Card'."
}

$tmpUri = ([System.Uri]$tmpHtmlPath).AbsoluteUri

try {
    foreach ($l in $langs) {
        foreach ($c in $cards) {
            $outFile = Join-Path $outputDir ("{0}_{1}.png" -f $l, $c.id)
            $url = "{0}?lang={1}&card={2}" -f $tmpUri, $l, $c.id

            Write-Host "Rendering $l/$($c.id) -> $outFile"
            $proc = Start-Process -FilePath $edgePath -ArgumentList @(
                "--headless=new",
                "--disable-gpu",
                "--hide-scrollbars",
                "--window-size=1920,1080",
                "--force-device-scale-factor=1",
                "--screenshot=$outFile",
                $url
            ) -Wait -PassThru -NoNewWindow

            if ($proc.ExitCode -ne 0 -or -not (Test-Path $outFile)) {
                throw "Edge failed to render $outFile (exit code: $($proc.ExitCode))"
            }
        }
    }
    Write-Host "Done! Rendered $($langs.Count * $cards.Count) showcase PNG(s) into $outputDir"
}
finally {
    if (Test-Path $tmpHtmlPath) {
        Remove-Item -Path $tmpHtmlPath -Force
    }
}
