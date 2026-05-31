function Search-SocialMedia {
    param (
        [string]$Platform,
        [string]$Keyword
    )
    $query = "site:$Platform `"$Keyword`""
    $encodedQuery = [uri]::EscapeDataString($query)
    $url = "https://www.google.com/search?q=$encodedQuery&num=20"
    
    Write-Host "正在搜尋 $Platform 上的 $Keyword..." -ForegroundColor Cyan
    
    $headers = @{
        "User-Agent" = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/119.0.0.0 Safari/537.36"
    }

    try {
        $response = Invoke-WebRequest -Uri $url -Headers $headers -UseBasicParsing
        # 使用正則表達式抓取連結和標題 (Google 的 HTML 結構較複雜，這是一個穩健的抓取方式)
        $results = [regex]::Matches($response.Content, '<a href="/url\?q=(https://(www\.)?(facebook|instagram)\.com/[^&]+)&amp;.*?<h3.*?>(.*?)</h3>')
        
        return $results | ForEach-Object {
            [PSCustomObject]@{
                平台 = $Platform
                關鍵字 = $Keyword
                名稱 = $_.Groups[4].Value -replace '<.*?>', '' # 去除 HTML 標籤
                連結 = [uri]::UnescapeDataString($_.Groups[1].Value)
            }
        }
    } catch {
        Write-Host "搜尋 $Platform 時發生錯誤" -ForegroundColor Red
        return $null
    }
}

$keywords = @("滑雪學校", "滑雪教練")
$platforms = @("facebook.com", "instagram.com")
$allResults = @()

foreach ($k in $keywords) {
    foreach ($p in $platforms) {
        $res = Search-SocialMedia -Platform $p -Keyword $k
        if ($res) { $allResults += $res }
        Start-Sleep -Seconds 2 # 避免被 Google 暫時封鎖 IP
    }
}

if ($allResults.Count -gt 0) {
    $outputPath = Join-Path ([System.IO.Path]::Combine($env:USERPROFILE, "Desktop")) "滑雪搜尋結果.csv"
    $allResults | Export-Csv -Path $outputPath -NoTypeInformation -Encoding UTF8
    Write-Host "`n搜尋完成！" -ForegroundColor Green
    Write-Host "結果已儲存至桌面：滑雪搜尋結果.csv" -ForegroundColor Yellow
} else {
    Write-Host "未找到結果，可能是搜尋過於頻繁被 Google 攔截，請稍後再試。" -ForegroundColor Red
}
