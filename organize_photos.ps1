$sourcePath = "E:\滑雪照片"

if (-not (Test-Path $sourcePath)) {
    Write-Error "Source path $sourcePath does not exist."
    exit
}

# Get all files in the root of the source path
$files = Get-ChildItem -Path $sourcePath -File

Write-Host "Found $($files.Count) files to organize."

foreach ($file in $files) {
    # Use CreationTime as requested ("建立日期")
    # Alternatively, LastWriteTime could be used if CreationTime is just when it was copied to this drive
    $date = $file.CreationTime
    $folderName = $date.ToString("yyyy-MM-dd")
    $targetFolder = Join-Path -Path $sourcePath -ChildPath $folderName

    # Create folder if it doesn't exist
    if (-not (Test-Path $targetFolder)) {
        New-Item -Path $targetFolder -ItemType Directory | Out-Null
        Write-Host "Created folder: $folderName"
    }

    # Move file to the target folder
    $destination = Join-Path -Path $targetFolder -ChildPath $file.Name
    
    # Handle filename collision
    if (Test-Path $destination) {
        $newName = "$($file.BaseName)_$($date.ToString("HHmmss"))$($file.Extension)"
        $destination = Join-Path -Path $targetFolder -ChildPath $newName
    }

    try {
        Move-Item -Path $file.FullName -Destination $destination -ErrorAction Stop
        Write-Host "Moved: $($file.Name) -> $folderName"
    } catch {
        Write-Error "Failed to move $($file.Name): $($_.Exception.Message)"
    }
}

Write-Host "Organization complete."
