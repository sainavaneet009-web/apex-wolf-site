@echo off
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
"$root = Join-Path (Get-Location) 'assets\books'; ^
$folders = @(); ^
if (Test-Path $root) { ^
  Get-ChildItem -Path $root -Directory | Sort-Object Name | ForEach-Object { ^
    $dir = $_; ^
    $pdfs = Get-ChildItem -Path $dir.FullName -File -Filter '*.pdf' | Sort-Object Name; ^
    if ($pdfs.Count -gt 0) { ^
      $fName = (Get-Culture).TextInfo.ToTitleCase(($dir.Name -replace '[-_]+',' ')); ^
      $books = @(); ^
      foreach ($p in $pdfs) { ^
        $bTitle = (Get-Culture).TextInfo.ToTitleCase((($p.BaseName) -replace '[-_]+',' ')); ^
        $books += [PSCustomObject]@{ title = $bTitle; description = 'Official Apex Wolf PDF edition.'; filename = $p.Name }; ^
      } ^
      $folders += [PSCustomObject]@{ slug = $dir.Name; name = $fName; books = $books }; ^
    } ^
  } ^
}; ^
$cfg = [PSCustomObject]@{ headline = 'The Night Library.'; subheadline = 'Curated books and guides from Apex Wolf—organized by folder for instant PDF download on any device.'; folders = $folders }; ^
$json = $cfg | ConvertTo-Json -Depth 6; ^
$html = Get-Content -Path 'index.html' -Raw -Encoding UTF8; ^
$newBlock = '<script id="apex-wolf-library" type="application/json">' + "`n" + $json + "`n  </script>"; ^
$html = [regex]::Replace($html, '<script id="apex-wolf-library" type="application/json">[\s\S]*?</script>', [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $newBlock }); ^
[System.IO.File]::WriteAllText((Join-Path (Get-Location) 'index.html'), $html, [System.Text.UTF8Encoding]::new($false)); ^
Write-Host 'Updated index.html with' $folders.Count 'folder(s).' -ForegroundColor Green"
pause
