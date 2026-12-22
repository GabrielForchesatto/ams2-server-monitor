# Monitor do servidor dedicado do AMS2.
# Espera o DedicatedServerCmd abrir, grava 1 linha por segundo em dados\AAAA-MM-DD_HHmm_sleepNN.csv
# e para sozinho quando o servidor fecha, quando existir o arquivo PARAR ou depois de MaxHoras.
param([double]$MaxHoras = 5, [string]$Processo = 'DedicatedServerCmd',
  [string]$Servidor = 'C:\Program Files (x86)\Steam\steamapps\common\Automobilista 2 - Dedicated Server')
$ErrorActionPreference = 'SilentlyContinue'
[Threading.Thread]::CurrentThread.CurrentCulture = [Globalization.CultureInfo]::InvariantCulture
(Get-Process -Id $PID).PriorityClass = 'BelowNormal'

$base = $PSScriptRoot
$parar = Join-Path $base 'PARAR'
Remove-Item $parar -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force (Join-Path $base 'dados') | Out-Null

while (-not (Get-Process $Processo)) {
  if (Test-Path $parar) { Remove-Item $parar; return }
  Start-Sleep -Seconds 10
}

$sleep = ''
$m = Select-String -Path (Join-Path $Servidor 'server.cfg') -Pattern '^\s*sleepActive\s*:\s*(\d+)'
if ($m) { $sleep = $m.Matches[0].Groups[1].Value }
$out = Join-Path $base ("dados\{0}_sleep{1}.csv" -f (Get-Date -Format 'yyyy-MM-dd_HHmm'), $sleep)

$gw = (Get-NetRoute -DestinationPrefix '0.0.0.0/0' | Sort-Object RouteMetric | Select-Object -First 1).NextHop
$adapter = (Get-NetAdapter -Physical | Where-Object Status -eq 'Up' | Select-Object -First 1).Name
$ping = New-Object System.Net.NetworkInformation.Ping

function Snap($name) {
  $p = Get-Process -Name $name | Select-Object -First 1
  if (-not $p) { return $null }
  $th = @{}
  foreach ($t in $p.Threads) { try { $th[$t.Id] = $t.TotalProcessorTime.TotalMilliseconds } catch {} }
  [pscustomobject]@{ Cpu = $p.TotalProcessorTime.TotalMilliseconds; Th = $th; WS = $p.WorkingSet64 }
}

$null = Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor
$prevS = Snap $Processo; $prevG = Snap 'AMS2AVX'
$prevN = Get-NetAdapterStatistics -Name $adapter
$sw = [Diagnostics.Stopwatch]::StartNew(); $last = 0.0
'hora,dt_ms,srv_cpu,srv_thread_max,srv_ram_mb,jogo_cpu,pc_cpu,nucleo_max,ram_livre_mb,falhas_pag_s,upload_kbps,download_kbps,ping_roteador,ping_internet' | Out-File $out -Encoding utf8

while ($sw.Elapsed.TotalHours -lt $MaxHoras) {
  Start-Sleep -Milliseconds 1000
  if (Test-Path $parar) { Remove-Item $parar; break }
  $now = $sw.Elapsed.TotalMilliseconds; $dt = $now - $last; $last = $now
  $s = Snap $Processo
  if (-not $s) { break }
  $g = Snap 'AMS2AVX'
  $srvCpu = ''; $srvMax = ''; $ws = ''
  if ($prevS) {
    $srvCpu = [math]::Round(($s.Cpu - $prevS.Cpu) / $dt * 100, 1)
    $mx = 0; foreach ($k in $s.Th.Keys) { if ($prevS.Th.ContainsKey($k)) { $d = $s.Th[$k] - $prevS.Th[$k]; if ($d -gt $mx) { $mx = $d } } }
    $srvMax = [math]::Round($mx / $dt * 100, 1); $ws = [math]::Round($s.WS / 1MB)
  }
  $gameCpu = ''; if ($g -and $prevG) { $gameCpu = [math]::Round(($g.Cpu - $prevG.Cpu) / $dt * 100, 1) }
  $prevS = $s; $prevG = $g
  $cores = Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor
  $tot = ($cores | Where-Object Name -eq '_Total').PercentProcessorTime
  $mc = ($cores | Where-Object Name -ne '_Total' | Measure-Object PercentProcessorTime -Maximum).Maximum
  $mem = Get-CimInstance Win32_PerfFormattedData_PerfOS_Memory
  $n = Get-NetAdapterStatistics -Name $adapter
  $up = [math]::Round(($n.SentBytes - $prevN.SentBytes) * 8 / $dt); $dn = [math]::Round(($n.ReceivedBytes - $prevN.ReceivedBytes) * 8 / $dt); $prevN = $n
  $pg = -1; try { $r = $ping.Send($gw, 500); if ($r.Status -eq 'Success') { $pg = $r.RoundtripTime } } catch {}
  $pi = -1; try { $r = $ping.Send('1.1.1.1', 800); if ($r.Status -eq 'Success') { $pi = $r.RoundtripTime } } catch {}
  (@((Get-Date -Format 'HH:mm:ss'), [math]::Round($dt), $srvCpu, $srvMax, $ws, $gameCpu, $tot, $mc, $mem.AvailableMBytes, $mem.PagesInputPersec, $up, $dn, $pg, $pi) -join ',') | Out-File $out -Append -Encoding utf8
}
