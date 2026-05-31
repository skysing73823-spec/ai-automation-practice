$drive = "E:\"
$targetName = "滑雪照片"
$target = Get-ChildItem -Path $drive -Directory | Where-Object { $_.Name -like "*滑雪*" } | Select-Object -First 1

if ($target) {
    $sourcePath = $target.FullName
    Write-Host "Processing: $sourcePath"
    $shell = New-Object -ComObject Shell.Application
    $files = Get-ChildItem -Path $sourcePath -File
    
    foreach ($f in $files) {
        $folderPath = Split-Path $f.FullName
        $shellFolder = $shell.Namespace($folderPath)
        $shellFile = $shellFolder.ParseName($f.Name)
        $dateString = $shellFolder.GetDetailsOf($shellFile, 12)
        
        $targetDate = $null
        if ($dateString -match '(\d{4})[/-](\d{1,2})[/-](\d{1,2})') {
            $year = $matches[1]; $month = $matches[2]; $day = $matches[3]
            $folderName = "$year-$month-$day"
        } else {
            $folderName = $f.CreationTime.ToString("yyyy-MM-dd")
        }
        
        $destDir = Join-Path $sourcePath $folderName
        if (-not (Test-Path $destDir)) { New-Item -ItemType Directory -Path $destDir | Out-Null }
        
        $destPath = Join-Path $destDir $f.Name
        if (Test-Path $destPath) {
            $newName = "$($f.BaseName)_$($f.CreationTime.ToString('HHmmss'))$($f.Extension)"
            $destPath = Join-Path $destDir $newName
        }
        
        Move-Item -Path $f.FullName -Destination $destPath -Force
    }
    Write-Host "Done!"
} else {
    Write-Host "Folder not found."
}
