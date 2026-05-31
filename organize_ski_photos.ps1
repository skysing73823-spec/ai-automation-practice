# PowerShell Script to Organize Photos by Date Taken or Creation Date
$sourcePath = "E:\滑雪照片"

if (-not (Test-Path $sourcePath)) {
    Write-Host "Error: Source path $sourcePath not found." -ForegroundColor Red
    exit
}

$shell = New-Object -ComObject Shell.Application
$files = Get-ChildItem -Path $sourcePath -File

Write-Host "Found $($files.Count) files. Starting organization..."

foreach ($f in $files) {
    $folderPath = Split-Path $f.FullName
    $shellFolder = $shell.Namespace($folderPath)
    $shellFile = $shellFolder.ParseName($f.Name)
    
    # Property 12 is 'Date Taken' in most Windows versions
    $dateString = $shellFolder.GetDetailsOf($shellFile, 12)
    
    $targetDate = $null
    
    if ($dateString -match '\d{4}/\d{1,2}/\d{1,2}') {
        # Clean up hidden characters that sometimes appear in Shell properties
        $cleanDateString = $dateString -replace '[^0-9/: ]', ''
        if ($cleanDateString -match '(\d{4})/(\d{1,2})/(\d{1,2})') {
            $targetDate = [DateTime]::ParseExact($matches[0], "yyyy/M/d", $null)
        }
    }
    
    # Fallback to CreationTime if Date Taken is not found
    if (-not $targetDate) {
        $targetDate = $f.CreationTime
    }

    $folderName = $targetDate.ToString("yyyy-MM-dd")
    $destDir = Join-Path $sourcePath $folderName

    if (-not (Test-Path $destDir)) {
        New-Item -ItemType Directory -Path $destDir | Out-Null
        Write-Host "Created folder: $folderName" -ForegroundColor Cyan
    }

    $destPath = Join-Path $destDir $f.Name
    
    # Handle filename collision
    if (Test-Path $destPath) {
        $counter = 1
        while (Test-Path $destPath) {
            $newName = "$($f.BaseName)_$($counter)$($f.Extension)"
            $destPath = Join-Path $destDir $newName
            $counter++
        }
    }

    try {
        Move-Item -Path $f.FullName -Destination $destPath -ErrorAction Stop
        Write-Host "Moved: $($f.Name) -> $folderName"
    } catch {
        Write-Host "Failed to move $($f.Name): $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host "All done!" -ForegroundColor Green
