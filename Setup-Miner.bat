@echo off
setlocal
:: ============================================================================
:: PRL-PoolHopper — Transparent One-Click Miner Setup Assistant
:: 100% plaintext script (right-click -> Edit to inspect every line).
:: - Detects your PRL miner launch .bat or redpearl.toml
:: - Shows a Windows confirmation popup with the exact Before -> After diff
:: - Backs up your original file (*.prl-poolhopper.bak) before any edit
:: - NEVER modifies your wallet address, worker name, or GPU overclocks
:: ============================================================================
set "HOPPER_DIR=%~dp0"
set "PROXY_ADDR=127.0.0.1:3333"
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -Command ^
  "$ErrorActionPreference='Stop';" ^
  "Add-Type -AssemblyName System.Windows.Forms;" ^
  "$hopperDir = '%HOPPER_DIR%'.TrimEnd('\');" ^
  "$proxy = '%PROXY_ADDR%';" ^
  "$knownProcs = @('redpearl-miner','SRBMiner-MULTI','bzminer','peakminer','onezerominer','spinelminer','krig-miner');" ^
  "$candidate = $null;" ^
  "$detectedMiner = $null;" ^
  "foreach($pn in $knownProcs){" ^
  "  $p = Get-CimInstance Win32_Process -Filter \"Name='$pn.exe'\" -ErrorAction SilentlyContinue | Select-Object -First 1;" ^
  "  if($p){" ^
  "    $detectedMiner = $pn;" ^
  "    if($p.CommandLine -match '([A-Za-z]:\\[^\"''\s]+\.(?:toml|bat|cmd))' -and (Test-Path $Matches[1])){ $candidate = $Matches[1]; break }" ^
  "    if($p.ExecutablePath){" ^
  "      $dir = Split-Path -Parent $p.ExecutablePath;" ^
  "      $f = Get-ChildItem -Path $dir -Include 'redpearl.toml','*pearl*.bat','*prl*.bat','*.bat' -File -ErrorAction SilentlyContinue | Select-Object -First 1;" ^
  "      if($f){ $candidate = $f.FullName; break }" ^
  "    }" ^
  "  }" ^
  "}" ^
  "if(-not $candidate){" ^
  "  $dlg = New-Object System.Windows.Forms.OpenFileDialog;" ^
  "  $dlg.Title = 'PRL-PoolHopper Setup: Select your miner .bat or redpearl.toml';" ^
  "  $dlg.Filter = 'Miner Scripts (*.bat;*.cmd;*.toml)|*.bat;*.cmd;*.toml|All Files (*.*)|*.*';" ^
  "  if($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK){ exit 0 }" ^
  "  $candidate = $dlg.FileName;" ^
  "}" ^
  "$orig = Get-Content -Raw -Path $candidate;" ^
  "$ext = [System.IO.Path]::GetExtension($candidate).ToLowerInvariant();" ^
  "$updated = $orig;" ^
  "$minerType = 'Generic PRL Miner';" ^
  "if($ext -eq '.toml' -or $orig -match '(?im)^\s*pool\s*='){" ^
  "  $minerType = 'redPeaRL (TOML)';" ^
  "  if($updated -match '(?im)^\s*pool\s*='){" ^
  "    $updated = [regex]::Replace($updated, '(?im)^(\s*pool\s*=\s*)""[^""]*""', ('$1""stratum+tcp://' + $proxy + '""'));" ^
  "  } else { $updated = 'pool = ""stratum+tcp://' + $proxy + '""' + [Environment]::NewLine + $updated }" ^
  "  $updated = [regex]::Replace($updated, '(?im)^(\s*tls\s*=\s*)true\b', '${1}false');" ^
  "} elseif($orig -match '(?i)srbminer'){" ^
  "  $minerType = 'SRBMiner-Multi';" ^
  "  $updated = [regex]::Replace($updated, '(?i)(--pool\s+)(?:""[^""]+""|\S+)', ('${1}' + $proxy));" ^
  "  if($updated -match '(?i)--tls\s+\S+'){ $updated = [regex]::Replace($updated, '(?i)(--tls\s+)\S+', '$1false') } else { $updated = [regex]::Replace($updated, '(?i)(--pool\s+\S+)', '$1 --tls false') }" ^
  "} elseif($orig -match '(?i)spinelminer'){" ^
  "  $minerType = 'SpinelMiner';" ^
  "  $updated = [regex]::Replace($updated, '(?i)((?:-o|--url|--pool)\s+)(?:""[^""]+""|\S+)', ('$1stratum+tcp://' + $proxy));" ^
  "  if($updated -notmatch '(?i)--pool-dialect'){ $updated = [regex]::Replace($updated, '(?i)((?:-o|--url|--pool)\s+\S+)', '$1 --pool-dialect kryptex') }" ^
  "} elseif($orig -match '(?i)bzminer'){" ^
  "  $minerType = 'BZMiner';" ^
  "  $updated = [regex]::Replace($updated, '(?i)(-p\s+)(?:""[^""]+""|\S+)', ('$1stratum+tcp://' + $proxy));" ^
  "} elseif($orig -match '(?i)onezerominer'){" ^
  "  $minerType = 'OneZeroMiner';" ^
  "  $updated = [regex]::Replace($updated, '(?i)((?:-o|--pool)\s+)(?:""[^""]+""|\S+)', ('${1}' + $proxy));" ^
  "} elseif($orig -match '(?i)peakminer'){" ^
  "  $minerType = 'PeakMiner';" ^
  "  $updated = [regex]::Replace($updated, '(?i)((?:-o|--url)\s+)(?:""[^""]+""|\S+)', ('${1}' + $proxy));" ^
  "} elseif($orig -match '(?i)krig'){" ^
  "  $minerType = 'KRig';" ^
  "  $updated = [regex]::Replace($updated, '(?i)((?:-o|--url|--pool)\s+)(?:""[^""]+""|\S+)', ('$1stratum+tcp://' + $proxy));" ^
  "} else {" ^
  "  $updated = [regex]::Replace($updated, '(?i)(stratum\+(?:tcp|ssl|tls)://[^\s""]+)', ('stratum+tcp://' + $proxy));" ^
  "}" ^
  "if($updated -eq $orig){" ^
  "  [System.Windows.Forms.MessageBox]::Show('No pool address change was needed (or pool flag not recognized) in:' + [Environment]::NewLine + $candidate + [Environment]::NewLine + [Environment]::NewLine + 'See docs\miners.md for manual examples.', 'PRL-PoolHopper Setup', 'OK', 'Information') | Out-Null;" ^
  "  exit 0;" ^
  "}" ^
  "$bak = $candidate + '.prl-poolhopper.bak';" ^
  "$origLines = $orig -split '\r?\n'; $newLines = $updated -split '\r?\n';" ^
  "$diffText = '';" ^
  "for($i=0; $i -lt [Math]::Max($origLines.Count,$newLines.Count); $i++){" ^
  "  $a = if($i -lt $origLines.Count){$origLines[$i]}else{''};" ^
  "  $b = if($i -lt $newLines.Count){$newLines[$i]}else{''};" ^
  "  if($a -ne $b){ $diffText += ('- ' + $a + [Environment]::NewLine + '+ ' + $b + [Environment]::NewLine) }" ^
  "}" ^
  "if($diffText.Length -gt 700){ $diffText = $diffText.Substring(0,700) + '...' }" ^
  "$msg = 'Detected Miner: ' + $minerType + [Environment]::NewLine +" ^
  "  'Target File: ' + $candidate + [Environment]::NewLine +" ^
  "  'Backup File: ' + $bak + [Environment]::NewLine + [Environment]::NewLine +" ^
  "  'Planned Change (wallet address is NOT modified):' + [Environment]::NewLine + $diffText + [Environment]::NewLine +" ^
  "  'Apply this change and create Start-Mining-With-Hopper.bat?';" ^
  "$ans = [System.Windows.Forms.MessageBox]::Show($msg, 'PRL-PoolHopper — Confirm Miner Setup', 'YesNo', 'Question');" ^
  "if($ans -ne [System.Windows.Forms.DialogResult]::Yes){ exit 0 }" ^
  "if(-not (Test-Path $bak)){ Copy-Item -Path $candidate -Destination $bak };" ^
  "[System.IO.File]::WriteAllText($candidate, $updated, [System.Text.UTF8Encoding]::new($false));" ^
  "$restoreBat = Join-Path $hopperDir 'Restore-Miner-Config.bat';" ^
  "@('@echo off','copy /Y \"' + $bak + '\" \"' + $candidate + '\"','echo Restored original miner config from backup.','pause') | Set-Content -Path $restoreBat -Encoding ASCII;" ^
  "$startBat = Join-Path $hopperDir 'Start-Mining-With-Hopper.bat';" ^
  "$minerLaunch = if($ext -eq '.toml'){ 'echo Please start your redPeaRL miner now (its config already points to 127.0.0.1:3333).' } else { 'start \"PRL Miner\" /D \"' + (Split-Path -Parent $candidate) + '\" cmd /c \"' + $candidate + '\"' };" ^
  "@('@echo off','start \"PRL-PoolHopper\" /D \"' + $hopperDir + '\" \"' + (Join-Path $hopperDir 'prl-poolhopper.exe') + '\"','timeout /t 2 /nobreak >nul',$minerLaunch,'echo Dashboard: http://127.0.0.1:13380/') | Set-Content -Path $startBat -Encoding ASCII;" ^
  "$done = 'Setup completed!' + [Environment]::NewLine + [Environment]::NewLine +" ^
  "  '1. Original file backed up to:' + [Environment]::NewLine + '   ' + $bak + [Environment]::NewLine +" ^
  "  '2. Created launcher:' + [Environment]::NewLine + '   ' + $startBat + [Environment]::NewLine +" ^
  "  '3. Created 1-click undo script:' + [Environment]::NewLine + '   ' + $restoreBat + [Environment]::NewLine + [Environment]::NewLine +" ^
  "  'Next: Double-click Start-Mining-With-Hopper.bat (or restart your miner) and open http://127.0.0.1:13380/';" ^
  "[System.Windows.Forms.MessageBox]::Show($done, 'PRL-PoolHopper — Ready', 'OK', 'Information') | Out-Null;"
endlocal
