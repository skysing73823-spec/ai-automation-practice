$drive = "E:\"
# 28369 is the decimal for Unicode character '滑' (U+6ED1)
$char = [char]28369
$target = Get-ChildItem -Path $drive -Directory | Where-Object { $_.Name.StartsWith($char) } | Select-Object -First 1

if ($target) {
    $sourcePath = $target.FullName
    Write-Host "Found directory: $sourcePath"
    Write-Host "Searching all subdirectories... this may take a moment."
    
    # Get ALL files recursively
    $files = Get-ChildItem -Path $sourcePath -File -Recurse
    Write-Host "Total files found: $($files.Count)"
    
    $movedCount = 0
    $skippedCount = 0

    foreach ($f in $files) {
        # Determine target folder name based on Creation Time
        $y = $f.CreationTime.Year
        $m = $f.CreationTime.Month.ToString("00")
        $d = $f.CreationTime.Day.ToString("00")
        $folderName = "$y-$m-$d"
        
        $destDir = Join-Path $sourcePath $folderName
        
        # Skip if the file is already in the correct folder to avoid infinite loops or redundant moves
        if ($f.DirectoryName -eq $destDir) {
            $skippedCount++
            continue
        }

        if (-not (Test-Path $destDir)) { 
            New-Item -ItemType Directory -Path $destDir | Out-Null 
        }
        
        $destPath = Join-Path $destDir $f.Name
        # Handle filename collisions
        if (Test-Path $destPath) {
            $stamp = $f.CreationTime.ToString("HHmmss")
            $newName = "$($f.BaseName)_$($stamp)_$($movedCount)$($f.Extension)"
            $destPath = Join-Path $destDir $newName
        }
        
        try {
            Move-Item -Path $f.FullName -Destination $destPath -Force -ErrorAction Stop
            $movedCount++
            if ($movedCount % 50 -eq 0) { Write-Host "Processed $movedCount files..." }
        } catch {
            Write-Host "Could not move $($f.Name): $($_.Exception.Message)" -ForegroundColor Red
        }
    }
    Write-Host "Organization Complete!"
    Write-Host "Total Moved: $movedCount"
    Write-Host "Total Already Organized: $skippedCount"
} else {
    Write-Host "Target directory not found."
}
