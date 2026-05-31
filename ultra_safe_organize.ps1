$drive = "E:\"
# 28369 is the decimal for Unicode character '滑' (U+6ED1)
$char = [char]28369
$target = Get-ChildItem -Path $drive -Directory | Where-Object { $_.Name.StartsWith($char) } | Select-Object -First 1

if ($target) {
    $sourcePath = $target.FullName
    Write-Host "Directory found by Unicode ID."
    $files = Get-ChildItem -Path $sourcePath -File
    
    foreach ($f in $files) {
        # Use CreationTime to avoid any string issues
        $y = $f.CreationTime.Year
        $m = $f.CreationTime.Month.ToString("00")
        $d = $f.CreationTime.Day.ToString("00")
        $folderName = "$y-$m-$d"
        
        $destDir = Join-Path $sourcePath $folderName
        if (-not (Test-Path $destDir)) { New-Item -ItemType Directory -Path $destDir | Out-Null }
        
        $destPath = Join-Path $destDir $f.Name
        if (Test-Path $destPath) {
            $stamp = $f.CreationTime.ToString("HHmmss")
            $newName = "$($f.BaseName)_$stamp$($f.Extension)"
            $destPath = Join-Path $destDir $newName
        }
        
        Move-Item -Path $f.FullName -Destination $destPath -Force
    }
    Write-Host "Organization Complete!"
} else {
    Write-Host "Target directory not found."
}
