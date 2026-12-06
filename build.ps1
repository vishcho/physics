[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[A-Za-z0-9][A-Za-z0-9_-]*$')]
    [string]$Exam,

    [ValidateSet('blank', 'ans', 'all')]
    [string]$Version = 'all'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$Version = $Version.ToLowerInvariant()

function Find-XeLaTeX {
    $command = Get-Command xelatex -CommandType Application -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if ($command) {
        return $command.Source
    }

    $candidates = @()
    if ($env:LOCALAPPDATA) {
        $candidates += Join-Path $env:LOCALAPPDATA 'Programs\MiKTeX\miktex\bin\x64\xelatex.exe'
        $candidates += Join-Path $env:LOCALAPPDATA 'Programs\MiKTeX\miktex\bin\xelatex.exe'
        $candidates += Join-Path $env:LOCALAPPDATA 'TinyTeX\bin\windows\xelatex.exe'
    }
    if ($env:APPDATA) {
        $candidates += Join-Path $env:APPDATA 'TinyTeX\bin\windows\xelatex.exe'
        $candidates += Join-Path $env:APPDATA 'TinyTeX\bin\win32\xelatex.exe'
    }
    foreach ($programDirectory in @($env:ProgramFiles, ${env:ProgramFiles(x86)})) {
        if ($programDirectory) {
            $candidates += Join-Path $programDirectory 'MiKTeX\miktex\bin\x64\xelatex.exe'
            $candidates += Join-Path $programDirectory 'MiKTeX\miktex\bin\xelatex.exe'
        }
    }
    if ($env:SystemDrive) {
        $texLiveRoot = Join-Path $env:SystemDrive 'texlive'
        $texLiveVersions = Get-ChildItem -LiteralPath $texLiveRoot -Directory -ErrorAction SilentlyContinue |
            Sort-Object Name -Descending
        foreach ($texLiveVersion in $texLiveVersions) {
            $candidates += Join-Path $texLiveVersion.FullName 'bin\windows\xelatex.exe'
            $candidates += Join-Path $texLiveVersion.FullName 'bin\win32\xelatex.exe'
        }
    }
    foreach ($candidate in $candidates) {
        if (Test-Path -LiteralPath $candidate -PathType Leaf -ErrorAction SilentlyContinue) {
            return $candidate
        }
    }
    throw 'XeLaTeX was not found or is inaccessible. Install MiKTeX/TeX Live/TinyTeX, or add its bin directory to PATH, then run this script again.'
}

try {
    $examDirectory = Join-Path (Join-Path $PSScriptRoot 'exams') $Exam
    if (-not (Test-Path -LiteralPath $examDirectory -PathType Container)) {
        throw "Exam directory does not exist: $examDirectory"
    }
    $versions = if ($Version -eq 'all') { @('blank', 'ans') } else { @($Version) }
    foreach ($edition in $versions) {
        $entryPath = Join-Path (Join-Path $examDirectory $edition) 'main.tex'
        if (-not (Test-Path -LiteralPath $entryPath -PathType Leaf)) {
            throw "LaTeX entry file does not exist: $entryPath"
        }
    }
    $xeLaTeX = Find-XeLaTeX
    Write-Host "XeLaTeX: $xeLaTeX"

    foreach ($edition in $versions) {
        $editionDirectory = Join-Path $examDirectory $edition
        $buildDirectory = Join-Path (Join-Path $examDirectory 'build') $edition
        $jobName = "$Exam-$edition"
        $buildPdf = Join-Path $buildDirectory "$jobName.pdf"
        $publishedPdf = Join-Path $editionDirectory "$jobName.pdf"
        New-Item -ItemType Directory -Path $buildDirectory -Force | Out-Null
        if (Test-Path -LiteralPath $buildPdf) {
            Remove-Item -LiteralPath $buildPdf
        }

        Push-Location -LiteralPath $editionDirectory
        try {
            for ($pass = 1; $pass -le 2; $pass++) {
                Write-Host "Building $jobName (pass $pass/2)..."
                & $xeLaTeX '-no-shell-escape' '-halt-on-error' '-file-line-error' `
                    '-interaction=nonstopmode' "-jobname=$jobName" `
                    "-output-directory=../build/$edition" 'main.tex'
                if ($LASTEXITCODE -ne 0) {
                    throw "XeLaTeX failed for $jobName (exit $LASTEXITCODE). See $buildDirectory. The published PDF was not replaced."
                }
            }
        }
        finally {
            Pop-Location
        }

        if (-not (Test-Path -LiteralPath $buildPdf -PathType Leaf)) {
            throw "XeLaTeX did not produce the expected PDF: $buildPdf"
        }
        Copy-Item -LiteralPath $buildPdf -Destination $publishedPdf -Force
        Write-Host "PDF: $publishedPdf"
    }
}
catch {
    Write-Error -Message $_.Exception.Message -ErrorAction Continue
    exit 1
}
