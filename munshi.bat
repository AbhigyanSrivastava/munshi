@echo off
setlocal EnableExtensions EnableDelayedExpansion

set "SELF=%~f0"
set "NAME=%~n0"
set "SELFDIR=%~dp0"
set "ANIMATE="

:: Clean window title and dimensions
title MUNSHI // %NAME%
mode con: cols=72 lines=28 >nul 2>&1

:: 1. Log status if filename changed
for /f %%R in ('powershell -NoProfile -NonInteractive -Command "$self='%SELF%'; $name='%NAME%'; $last=''; $ll = Get-Content -LiteralPath $self -Stream tenderlog -ErrorAction SilentlyContinue | Where-Object { $_ -match '^\[' } | Select-Object -Last 1; if ($ll -and $ll -like '*] *') { $last = $ll.Substring($ll.IndexOf('] ')+2).Trim() }; if ($last -ne $name) { Add-Content -LiteralPath $self -Stream tenderlog -Value ('[' + (Get-Date -Format 'yyyy-MM-dd HH:mm') + '] ' + $name); Write-Output 'LOGGED' } else { Write-Output 'NOCHANGE' }"') do set "RESULT=%%R"

:MAIN_LOOP
cls
powershell -NoProfile -NonInteractive -Command ^
  "$self = '%SELF%';" ^
  "$name = '%NAME%';" ^
  "$res  = '%RESULT%';" ^
  "$anim = '%ANIMATE%';" ^
  "$esc  = [char]27;" ^
  "function rgb($r,$g,$b){ return \"$esc[38;2;${r};${g};${b}m\" }" ^
  "$rst  = \"$esc[0m\";" ^
  "$bld  = \"$esc[1m\";" ^
  "$dim  = \"$esc[2m\";" ^
  "$themes = @(" ^
  "  @{ id=0; name='Blood';  border=rgb 173 34 34;   accent=rgb 255 92 92;  active=rgb 255 92 92;  note=rgb 143 148 156; text=rgb 236 239 242; dur=rgb 229 57 57;   dim=rgb 115 120 128 }," ^
  "  @{ id=1; name='Viz';    border=rgb 102 217 239; accent=rgb 166 226 46; active=rgb 166 226 46; note=rgb 174 129 255; text=rgb 248 248 242; dur=rgb 230 219 116;  dim=rgb 117 113 94  }," ^
  "  @{ id=2; name='Dawn';   border=rgb 218 97 78;   accent=rgb 194 164 109;active=rgb 223 97 36;  note=rgb 139 147 136; text=rgb 214 208 197; dur=rgb 194 164 109; dim=rgb 100 100 100 }," ^
  "  @{ id=3; name='Forest'; border=rgb 53 208 177;  accent=rgb 118 179 161;active=rgb 53 208 177; note=rgb 185 110 114; text=rgb 222 255 255; dur=rgb 197 205 190; dim=rgb 75 105 85   }" ^
  ");" ^
  "$curTh = 0;" ^
  "$thStr = Get-Content -LiteralPath $self -Stream theme -ErrorAction SilentlyContinue | Select-Object -First 1;" ^
  "if ($thStr -match '^\d+$') { $curTh = [int]$thStr %% 4 };" ^
  "$th = $themes[$curTh];" ^
  "$lineDelay = if ($anim -eq '1') { 35 } else { 0 };" ^
  "function putLine($txt){ Write-Host $txt; if ($lineDelay -gt 0) { Start-Sleep -Milliseconds $lineDelay } }" ^
  "$tb = $th.border; $ta = $th.accent; $tact = $th.active; $tn = $th.note; $tt = $th.text; $td = $th.dur; $tdm = $th.dim;" ^
  "$hLine = [string][char]9472 * 66;" ^
  "putLine '';" ^
  "$thTag = '[' + $th.name + ']';" ^
  "$headerLeft = '  MUNSHI // STATUS TRACKER ';" ^
  "$padLen = 66 - $headerLeft.Length - $thTag.Length;" ^
  "if ($padLen -lt 2) { $padLen = 2 };" ^
  "putLine ($ta + $bld + $headerLeft + $rst + $tb + ([string][char]9472 * $padLen) + $rst + ' ' + $tdm + $thTag + $rst);" ^
  "$sysState = if ($res -eq 'LOGGED') { $tact + '+ Logged: ' + $name + $rst } elseif ($res -eq 'UNDONE') { $ta + '- Undone last' + $rst } else { $tdm + 'No change' + $rst };" ^
  "putLine ('  ' + $tdm + 'FILE: ' + $rst + $bld + $tt + $name + '.bat' + $rst + '      ' + $tdm + 'STATUS: ' + $rst + $sysState);" ^
  "putLine ('  ' + $tb + $hLine + $rst);" ^
  "putLine ('  ' + $tdm + 'UPDATE LOG' + $rst);" ^
  "putLine '';" ^
  "$lines = @(Get-Content -LiteralPath $self -Stream tenderlog -ErrorAction SilentlyContinue | Where-Object { $_.Trim() -ne '' });" ^
  "$ts = @(); $ix = @();" ^
  "for ($i=0; $i -lt $lines.Count; $i++) {" ^
  "  if ($lines[$i] -match '^\s*\[(\d{4}-\d{2}-\d{2} \d{2}:\d{2})\]') {" ^
  "    $ts += [DateTime]::ParseExact($Matches[1], 'yyyy-MM-dd HH:mm', $null);" ^
  "    $ix += $i;" ^
  "  }" ^
  "};" ^
  "$now = Get-Date;" ^
  "for ($i=0; $i -lt $lines.Count; $i++) {" ^
  "  $ln = $lines[$i];" ^
  "  if ($ln -match '^\s*->\s*(.*)$') {" ^
  "    putLine ('  ' + $tb + [char]9474 + '   ' + $tn + ':: note: ' + $Matches[1] + $rst);" ^
  "  } elseif ($ln -match '^\s*\[(\d{4}-\d{2}-\d{2} \d{2}:\d{2})\]\s*(.*)$') {" ^
  "    $p = [array]::IndexOf($ix, $i);" ^
  "    $isLatest = ($p -eq ($ix.Count - 1));" ^
  "    $dateFormatted = $Matches[1].Replace('-', '.');" ^
  "    $statPart = $Matches[2].Trim();" ^
  "    if ($p -ge 0 -and $p -lt ($ix.Count - 1)) {" ^
  "      $span = $ts[$p+1] - $ts[$p];" ^
  "      $dur = if ($span.TotalDays -ge 1) { [math]::Floor($span.TotalDays).ToString() + 'd' } elseif ($span.TotalHours -ge 1) { [math]::Floor($span.TotalHours).ToString() + 'h' } else { [math]::Max(1, [math]::Floor($span.TotalMinutes)).ToString() + 'm' };" ^
  "      $dStr = (' ' * (4 - $dur.Length)) + $dur;" ^
  "      putLine ('  ' + $tb + [char]9500 + [char]9472 + $rst + $tdm + '[' + $dateFormatted + ']' + $rst + $tb + [char]9472 + [char]9472 + $rst + $td + '(' + $dStr + ')' + $rst + $tb + [char]9472 + [char]9472 + $rst + ' ' + $bld + $tt + $statPart + $rst);" ^
  "    } elseif ($isLatest) {" ^
  "      $span = $now - $ts[$p];" ^
  "      $age = if ($span.TotalDays -ge 1) { [math]::Floor($span.TotalDays).ToString() + 'd ago' } elseif ($span.TotalHours -ge 1) { [math]::Floor($span.TotalHours).ToString() + 'h ago' } else { [math]::Max(1, [math]::Floor($span.TotalMinutes)).ToString() + 'm ago' };" ^
  "      putLine ('  ' + $tb + [char]9494 + [char]9472 + [char]9654 + $rst + $tact + '[' + $dateFormatted + ']' + $rst + $tb + [char]9472 + [char]9472 + $rst + $bld + $tact + '[ ' + $age + ' ]' + $rst + $tb + [char]9472 + [char]9472 + $rst + ' ' + $bld + $tt + $statPart + $rst + '  ' + $tact + [char]9664 + [char]9664 + [char]9664 + $rst);" ^
  "    };" ^
  "  }" ^
  "};" ^
  "putLine '';" ^
  "putLine ('  ' + $tb + $hLine + $rst);" ^
  "putLine ('  ' + $ta + '[N]' + $rst + ' Add Note   ' + $ta + '[T]' + $rst + ' Theme   ' + $ta + '[C]' + $rst + ' Copy Log   ' + $ta + '[U]' + $rst + ' Undo   ' + $ta + '[R]' + $rst + ' New Tracker   ' + $tdm + '[X]' + $rst + ' Close');"

set "ANIMATE="

choice /c NTUCRX /n
if %errorlevel%==1 goto :NOTE
if %errorlevel%==2 goto :THEME
if %errorlevel%==3 goto :UNDO
if %errorlevel%==4 goto :COPY
if %errorlevel%==5 goto :REPLICATE
if %errorlevel%==6 goto :END
goto :MAIN_LOOP

:UNDO
powershell -NoProfile -NonInteractive -Command ^
  "$self = '%SELF%';" ^
  "$lines = @(Get-Content -LiteralPath $self -Stream tenderlog -ErrorAction SilentlyContinue);" ^
  "if ($lines.Count -gt 0) {" ^
  "  $lastIdx = -1;" ^
  "  for ($i = $lines.Count - 1; $i -ge 0; $i--) {" ^
  "    if ($lines[$i] -match '^\s*\[') { $lastIdx = $i; break }" ^
  "  };" ^
  "  if ($lastIdx -ge 0) {" ^
  "    $newLines = @();" ^
  "    for ($i = 0; $i -lt $lastIdx; $i++) { $newLines += $lines[$i] };" ^
  "    Set-Content -LiteralPath $self -Stream tenderlog -Value $newLines;" ^
  "    Write-Output 'OK';" ^
  "  }" ^
  "}" >nul 2>&1
set "RESULT=UNDONE"
goto :MAIN_LOOP

:THEME
powershell -NoProfile -NonInteractive -Command ^
  "$self = '%SELF%';" ^
  "$cur = 0;" ^
  "$s = Get-Content -LiteralPath $self -Stream theme -ErrorAction SilentlyContinue | Select-Object -First 1;" ^
  "if ($s -match '^\d+$') { $cur = [int]$s };" ^
  "$next = ($cur + 1) %% 4;" ^
  "Set-Content -LiteralPath $self -Stream theme -Value $next;"
set "RESULT=NOCHANGE"
set "ANIMATE=1"
goto :MAIN_LOOP

:COPY
powershell -NoProfile -NonInteractive -Command "Get-Content -LiteralPath '%SELF%' -Stream tenderlog -ErrorAction SilentlyContinue | Set-Clipboard"
echo.
echo   Copied to clipboard!
timeout /t 1 >nul
goto :MAIN_LOOP

:NOTE
echo.
powershell -NoProfile -Command ^
  "$note = Read-Host '  Enter note';" ^
  "if ($note -and $note.Trim() -ne '') {" ^
  "  Add-Content -LiteralPath '%SELF%' -Stream tenderlog -Value ('    -> ' + $note.Trim());" ^
  "  Write-Host '  Note added!';" ^
  "} else {" ^
  "  Write-Host '  Cancelled.';" ^
  "}"
timeout /t 1 >nul
goto :MAIN_LOOP

:REPLICATE
echo.
powershell -NoProfile -Command ^
  "$targetDir = '%SELFDIR%';" ^
  "$n = Read-Host '  Enter name for new tracker';" ^
  "if ($n -and $n.Trim() -ne '') {" ^
  "  $baseName = $n.Trim();" ^
  "  if (-not $baseName.EndsWith('.bat', [System.StringComparison]::OrdinalIgnoreCase)) { $baseName += '.bat' };" ^
  "  $dest = Join-Path $targetDir $baseName;" ^
  "  if (Test-Path -LiteralPath $dest) {" ^
  "    Write-Host ('  File already exists in ' + $targetDir) -ForegroundColor Yellow;" ^
  "  } else {" ^
  "    Copy-Item -LiteralPath '%SELF%' -Destination $dest -Force;" ^
  "    Remove-Item -LiteralPath $dest -Stream tenderlog -ErrorAction SilentlyContinue;" ^
  "    Write-Host ('  Created: ' + $dest) -ForegroundColor Green;" ^
  "  }" ^
  "} else {" ^
  "  Write-Host '  Cancelled.';" ^
  "}"
timeout /t 2 >nul
goto :MAIN_LOOP

:END
endlocal
