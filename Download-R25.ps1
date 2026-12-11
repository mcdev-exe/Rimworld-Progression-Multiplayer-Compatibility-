#requires -Version 5.1
[CmdletBinding()]
param([string]$Destination, [switch]$DownloadOnly)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2

function Test-VerifiedFile {
    param([string]$Path, [long]$Bytes, [string]$Sha256)
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $false }
    if ((Get-Item -LiteralPath $Path).Length -ne $Bytes) { return $false }
    $algorithm = [Security.Cryptography.SHA256]::Create()
    $stream = [IO.File]::OpenRead($Path)
    try { $hash = [BitConverter]::ToString($algorithm.ComputeHash($stream)).Replace('-', '').ToLowerInvariant() }
    finally { $stream.Dispose(); $algorithm.Dispose() }
    return $hash -eq $Sha256
}

function Assert-DownloadManifest {
    param($Manifest)
    if ($Manifest.Schema -ne 1 -or
        $Manifest.Repository -cne 'mcdev-exe/Rimworld-Progression-Multiplayer-Compatibility-' -or
        $Manifest.Tag -cne 'r25-first-session' -or
        $Manifest.BuildId -cne 'progression-r25-first-session-94ea34c51e3d' -or
        $Manifest.ArchiveName -cne 'Progression-R25.rar' -or
        $Manifest.PackRoot -cne 'Progression First Session R25' -or
        $Manifest.ArchiveSha256 -notmatch '^[a-f0-9]{64}$' -or $Manifest.ArchiveBytes -le 0) {
        throw 'Unexpected R25 download manifest. Do not bypass this check.'
    }
    if (@($Manifest.Parts).Count -lt 1 -or @($Manifest.Parts).Count -gt 99) { throw 'Invalid part count.' }
    [long]$total = 0
    $number = 0
    foreach ($part in $Manifest.Parts) {
        $number++
        $expected = 'Progression-R25.part{0:D2}.bin' -f $number
        if ($part.Name -cne $expected -or $part.Bytes -le 0 -or $part.Bytes -ge 2147483648 -or
            $part.Sha256 -notmatch '^[a-f0-9]{64}$') { throw "Invalid archive part $number." }
        $total += [long]$part.Bytes
    }
    if ($total -ne $Manifest.ArchiveBytes) { throw 'Archive parts do not match the expected total size.' }
}

function Get-VerifiedDownload {
    param([string]$Uri, [string]$Path, [long]$Bytes, [string]$Sha256)
    if (Test-Path -LiteralPath $Path) {
        if (Test-VerifiedFile $Path $Bytes $Sha256) { Write-Host "Verified existing $(Split-Path $Path -Leaf)"; return }
        throw "Existing file does not match this release: $Path. Move it aside before retrying; it has been preserved."
    }
    $partial = $Path + '.partial'
    [long]$offset = 0
    if (Test-Path -LiteralPath $partial) {
        if (-not (Test-Path -LiteralPath $partial -PathType Leaf)) { throw "Not a file: $partial" }
        $offset = (Get-Item -LiteralPath $partial).Length
        if ($offset -gt $Bytes) { throw "Incomplete file is too large. Move it aside: $partial" }
    }
    if ($offset -lt $Bytes) {
        Add-Type -AssemblyName System.Net.Http
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        $client = New-Object Net.Http.HttpClient
        $client.Timeout = [TimeSpan]::FromHours(12)
        $request = New-Object Net.Http.HttpRequestMessage([Net.Http.HttpMethod]::Get, $Uri)
        $request.Headers.UserAgent.ParseAdd('Progression-R25-Downloader/1.0')
        if ($offset -gt 0) { $request.Headers.Range = New-Object Net.Http.Headers.RangeHeaderValue($offset, $null) }
        $response = $null; $inputStream = $null; $outputStream = $null
        try {
            $response = $client.SendAsync($request, [Net.Http.HttpCompletionOption]::ResponseHeadersRead).GetAwaiter().GetResult()
            if ([int]$response.StatusCode -eq 200) {
                # A server that ignores Range must restart this helper-owned incomplete file.
                $offset = 0
            } elseif ([int]$response.StatusCode -eq 206) {
                $range = $response.Content.Headers.ContentRange
                if ($null -eq $range -or $range.From -ne $offset -or $range.Length -ne $Bytes -or $range.To -ne ($Bytes - 1)) {
                    throw 'Server returned an unexpected byte range.'
                }
            } else { $response.EnsureSuccessStatusCode() | Out-Null; throw 'Unexpected download response.' }
            $length = $response.Content.Headers.ContentLength
            if ($null -ne $length -and $length -ne ($Bytes - $offset)) { throw 'Server returned an unexpected file length.' }
            $mode = [IO.FileMode]::Create
            if ($offset -gt 0) { $mode = [IO.FileMode]::Append }
            $inputStream = $response.Content.ReadAsStreamAsync().GetAwaiter().GetResult()
            $outputStream = [IO.File]::Open($partial, $mode, [IO.FileAccess]::Write, [IO.FileShare]::None)
            $buffer = New-Object byte[] (1024 * 1024)
            [long]$received = $offset
            $clock = [Diagnostics.Stopwatch]::StartNew()
            [long]$lastProgress = -1000
            while (($read = $inputStream.Read($buffer, 0, $buffer.Length)) -gt 0) {
                if ($received + $read -gt $Bytes) { throw 'Download exceeded its expected size.' }
                $outputStream.Write($buffer, 0, $read)
                $received += $read
                if ($clock.ElapsedMilliseconds - $lastProgress -gt 1000) {
                    Write-Progress -Activity (Split-Path $Path -Leaf) -Status ('{0:N0} / {1:N0} MiB' -f ($received / 1MB), ($Bytes / 1MB)) -PercentComplete ([int](100 * $received / $Bytes))
                    $lastProgress = $clock.ElapsedMilliseconds
                }
            }
        } finally {
            if ($null -ne $outputStream) { $outputStream.Dispose() }
            if ($null -ne $inputStream) { $inputStream.Dispose() }
            if ($null -ne $response) { $response.Dispose() }
            $request.Dispose(); $client.Dispose()
            Write-Progress -Activity (Split-Path $Path -Leaf) -Completed
        }
    }
    if (-not (Test-VerifiedFile $partial $Bytes $Sha256)) {
        throw "Download is incomplete or its checksum failed: $partial. Rerun to resume a short file. If the file is complete but corrupt, move it aside first."
    }
    Move-Item -LiteralPath $partial -Destination $Path
    Write-Host "Downloaded and verified $(Split-Path $Path -Leaf)"
}

function Join-VerifiedArchive {
    param($Manifest, [string]$Directory)
    $archive = Join-Path $Directory $Manifest.ArchiveName
    if (Test-Path -LiteralPath $archive) {
        if (Test-VerifiedFile $archive $Manifest.ArchiveBytes $Manifest.ArchiveSha256) { return $archive }
        throw "An existing archive differs from this release. Move it aside: $archive"
    }
    foreach ($part in $Manifest.Parts) {
        if (-not (Test-VerifiedFile (Join-Path $Directory $part.Name) $part.Bytes $part.Sha256)) {
            throw "Missing or changed part: $($part.Name)"
        }
    }
    $partial = $archive + '.joining-' + [Guid]::NewGuid().ToString('N')
    $stream = [IO.File]::Open($partial, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write, [IO.FileShare]::None)
    try {
        foreach ($part in $Manifest.Parts) {
            Write-Host "Joining $($part.Name)"
            $inputFile = [IO.File]::OpenRead((Join-Path $Directory $part.Name))
            try { $inputFile.CopyTo($stream, 4MB) } finally { $inputFile.Dispose() }
        }
    } finally { $stream.Dispose() }
    if (-not (Test-VerifiedFile $partial $Manifest.ArchiveBytes $Manifest.ArchiveSha256)) { throw "Joined archive failed verification: $partial" }
    Move-Item -LiteralPath $partial -Destination $archive
    return $archive
}

function Expand-VerifiedPack {
    param($Manifest, [string]$Archive, [string]$Directory, [string]$SevenZip)
    $target = Join-Path $Directory $Manifest.PackRoot
    $receipt = Join-Path $Directory 'extraction-receipt.json'
    if (Test-Path -LiteralPath $target) {
        if ((Test-Path -LiteralPath $receipt -PathType Leaf) -and (Test-Path -LiteralPath (Join-Path $target 'Manifests\release.json') -PathType Leaf)) {
            $prior = Get-Content -LiteralPath $receipt -Raw | ConvertFrom-Json
            $release = Get-Content -LiteralPath (Join-Path $target 'Manifests\release.json') -Raw | ConvertFrom-Json
            if ($prior.ArchiveSha256 -eq $Manifest.ArchiveSha256 -and $release.BuildId -eq $Manifest.BuildId -and
                (Test-Path -LiteralPath (Join-Path $target 'Setup.cmd') -PathType Leaf)) { return $target }
        }
        throw "An installation already exists without a matching receipt. Choose another Destination; nothing was overwritten: $target"
    }
    if (Test-Path -LiteralPath $receipt) { throw "Existing extraction receipt without its installation. Choose another Destination: $Directory" }
    if (-not (Test-VerifiedFile $Archive $Manifest.ArchiveBytes $Manifest.ArchiveSha256)) { throw 'Archive changed before extraction.' }
    $stage = Join-Path $Directory ('Extracting-' + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $stage | Out-Null
    Write-Host 'Extracting the pack. This may take several minutes.'
    & $SevenZip x -y "-o$stage" $Archive | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "Extraction failed. Partial output preserved in $stage" }
    $extracted = Join-Path $stage $Manifest.PackRoot
    $release = Get-Content -LiteralPath (Join-Path $extracted 'Manifests\release.json') -Raw | ConvertFrom-Json
    if ($release.BuildId -ne $Manifest.BuildId -or -not (Test-Path -LiteralPath (Join-Path $extracted 'Setup.cmd') -PathType Leaf)) {
        throw "Extracted files do not match R25. Output preserved in $stage"
    }
    Move-Item -LiteralPath $extracted -Destination $target
    @{ ArchiveSha256 = $Manifest.ArchiveSha256; BuildId = $Manifest.BuildId; ExtractedUtc = [DateTime]::UtcNow.ToString('o') } |
        ConvertTo-Json | Set-Content -LiteralPath $receipt -Encoding UTF8
    # Only the empty staging directory created above is removed.
    Remove-Item -LiteralPath $stage
    return $target
}

# Dot-sourcing exposes the functions for small, isolated verification fixtures.
if ($MyInvocation.InvocationName -eq '.') { return }

try {
    # Resolve the default after script initialization, not during parameter binding.
    # A fresh Windows PowerShell process can have an empty PSScriptRoot there.
    if ([string]::IsNullOrWhiteSpace($Destination)) {
        $scriptFile = $PSCommandPath
        if ([string]::IsNullOrWhiteSpace($scriptFile)) { $scriptFile = $MyInvocation.MyCommand.Path }
        if ([string]::IsNullOrWhiteSpace($scriptFile)) { throw 'Save this script beside Download-R25.cmd and run that file.' }
        $Destination = Join-Path ([IO.Path]::GetDirectoryName([IO.Path]::GetFullPath($scriptFile))) 'R25-Download'
    }
    $base = 'https://github.com/mcdev-exe/Rimworld-Progression-Multiplayer-Compatibility-/releases/download/r25-first-session/'
    $manifestSha256 = 'fb4efedeb7d0e0ccf02c7c7e6dbcfc8a84bd1b6883269cfda2c265eef1bda83a'
    $manifestBytes = 1450
    $sevenZip = $null
    foreach ($candidate in @((Join-Path $env:ProgramFiles '7-Zip\7z.exe'), (Join-Path ${env:ProgramFiles(x86)} '7-Zip\7z.exe'))) {
        if (Test-Path -LiteralPath $candidate -PathType Leaf) { $sevenZip = $candidate; break }
    }
    if (-not $sevenZip) {
        $command = Get-Command 7z.exe -ErrorAction SilentlyContinue
        if ($command) { $sevenZip = $command.Source }
    }
    if (-not $sevenZip -and -not $DownloadOnly) { throw 'Install 7-Zip from https://www.7-zip.org/ and rerun this helper.' }
    $Destination = [IO.Path]::GetFullPath($Destination)
    New-Item -ItemType Directory -Path $Destination -Force | Out-Null
    Write-Host "R25 download folder: $Destination"
    Write-Host 'Allow about 40 GB of free space for parts, archive, extraction, and setup.'
    $manifestPath = Join-Path $Destination 'download-manifest.json'
    Get-VerifiedDownload ($base + 'download-manifest.json') $manifestPath $manifestBytes $manifestSha256
    $manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
    Assert-DownloadManifest $manifest
    foreach ($part in $manifest.Parts) {
        Get-VerifiedDownload ($base + $part.Name) (Join-Path $Destination $part.Name) $part.Bytes $part.Sha256
    }
    $archive = Join-VerifiedArchive $manifest $Destination
    if ($DownloadOnly) { Write-Host "Verified archive ready: $archive"; exit 0 }
    $pack = Expand-VerifiedPack $manifest $archive $Destination $sevenZip
    Write-Host "`nDownload complete. Open this folder and run Setup.cmd once:"
    Write-Host $pack
    Write-Host 'Each player supplies their own matching RimWorld installation and DLC.'
    exit 0
} catch {
    Write-Host "`nR25 download stopped: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
