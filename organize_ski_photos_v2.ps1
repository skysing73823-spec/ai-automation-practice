# Robust PowerShell Script to Organize Photos
# Search for the folder to avoid encoding issues
$targetFolder = Get-ChildItem -Path "E:\" -Directory | Where-Object { $_.Name -like "*滑雪照片*" } | Select-Object -First 1

if (-not $targetFolder) {
    Write-Host "找不到 '滑雪照片' 資料夾，請檢查路徑。" -ForegroundColor Red
    exit
}

$sourcePath = $targetFolder.FullName
Write-Host "找到資料夾: $sourcePath" -ForegroundColor Green

$shell = New-Object -ComObject Shell.Application
$files = Get-ChildItem -Path $sourcePath -File

Write-Host "共發現 $($files.Count) 個檔案，開始整理..."

foreach ($f in $files) {
    $folderPath = Split-Path $f.FullName
    $shellFolder = $shell.Namespace($folderPath)
    $shellFile = $shellFolder.ParseName($f.Name)
    
    # 拍攝日期屬性
    $dateString = $shellFolder.GetDetailsOf($shellFile, 12)
    $targetDate = $null
    
    if ($dateString -and ($dateString -replace '[^0-9]', '').Length -ge 8) {
        $cleanDateString = $dateString -replace '[^0-9/: ]', ''
        if ($cleanDateString -match '(\d{4})/(\d{1,2})/(\d{1,2})') {
            try {
                $targetDate = [DateTime]::ParseExact($matches[0], "yyyy/M/d", $null)
            } catch {}
        }
    }
    
    # 備用方案：建立日期
    if (-not $targetDate) {
        $targetDate = $f.CreationTime
    }

    $folderName = $targetDate.ToString("yyyy-MM-dd")
    $destDir = Join-Path $sourcePath $folderName

    if (-not (Test-Path $destDir)) {
        New-Item -ItemType Directory -Path $destDir | Out-Null
    }

    $destPath = Join-Path $destDir $f.Name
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
        # 減少輸出以加快速度，每處理 10 個顯示一次
        if ($global:fileCount % 10 -eq 0) { Write-Host -NoNewline "." }
        $global:fileCount++
    } catch {
        Write-Host "`n無法移動 $($f.Name): $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host "`n整理完成！" -ForegroundColor Green
