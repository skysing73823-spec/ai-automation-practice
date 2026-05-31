function Search-Ski {
    param (
        [string]$Site,
        [string]$Keyword
    )
    # Using Unicode encoding for keywords to ensure safety
    $encodedKeyword = [uri]::EscapeDataString($Keyword)
    $url = "https://www.google.com/search?q=site%3A$Site+`"$encodedKeyword`"&num=20"
    
    $headers = @{
        "User-Agent" = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/119.0.0.0 Safari/537.36"
    }

    try {
        $response = Invoke-WebRequest -Uri $url -Headers $headers -UseBasicParsing
        # Robust regex to catch links and titles from Google results
        $pattern = '<a href="/url\?q=(https://(www\.)?(' + $Site + ')/[^&]+)&amp;.*?<h3.*?>(.*?)</h3>'
        $results = [regex]::Matches($response.Content, $pattern)
        
        return $results | ForEach-Object {
            [PSCustomObject]@{
                Platform = $Site
                Keyword  = $Keyword
                Title    = $_.Groups[4].Value -replace '<.*?>', ''
                Link     = [uri]::UnescapeDataString($_.Groups[1].Value)
            }
        }
    } catch {
        return $null
    }
}

$k1 = [char]28369 + [char]38634 + [char]23416 + [char]26657 # 滑雪學校
$k2 = [char]28369 + [char]38634 + [char]25945 + [char]32244 # 滑雪教練

$keywords = @($k1, $k2)
$sites = @("facebook.com", "instagram.com")
$finalList = @()

foreach ($s in $sites) {
    foreach ($k in $keywords) {
        Write-Host "Searching $s for $k..."
        $res = Search-Ski -Site $s -Keyword $k
        if ($res) { $finalList += $res }
        Start-Sleep -Seconds 3
    }
}

if ($finalList.Count -gt 0) {
    $path = [System.IO.Path]::Combine($env:USERPROFILE, "Desktop", "Ski_Search_Results.csv")
    $finalList | Export-Csv -Path $path -NoTypeInformation -Encoding UTF8
    Write-Host "Success! Results saved to Desktop as Ski_Search_Results.csv"
} else {
    Write-Host "No results found. Google might be blocking requests, please try again later."
}
