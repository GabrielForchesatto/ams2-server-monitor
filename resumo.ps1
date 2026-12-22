# Resume a última coleta (ou a indicada) e compara com a anterior (ou com a indicada em -Comparar).
param([string]$Arquivo, [string]$Comparar)
[Threading.Thread]::CurrentThread.CurrentCulture = [Globalization.CultureInfo]::InvariantCulture
if (-not $Arquivo) { $Arquivo = (Get-ChildItem (Join-Path $PSScriptRoot 'dados\*.csv') | Sort-Object LastWriteTime | Select-Object -Last 1).FullName }
if (-not $Arquivo) { 'Nenhuma coleta em dados\.'; return }
if (-not $Comparar) { $Comparar = (Get-ChildItem (Join-Path (Split-Path $Arquivo) '*.csv') | Sort-Object Name | Where-Object { $_.Name -lt (Split-Path $Arquivo -Leaf) } | Select-Object -Last 1).FullName }
$d = Import-Csv $Arquivo -Encoding UTF8
# "Com carga" = segundos com upload acima de 1,5 Mbps (corrida com gente conectada)
$c = @($d | Where-Object { [double]$_.upload_kbps -gt 1500 })
if (-not $c.Count) { 'Sem segundos com carga (upload > 1,5 Mbps): usando a coleta inteira.'; $c = @($d) }

function P($rows, $col, $q) {
  $v = $rows | Where-Object { $_.$col -ne '' -and [double]$_.$col -ge 0 } | ForEach-Object { [double]$_.$col } | Sort-Object
  if (-not $v) { return $null }
  if ($q -eq 'med') { return [math]::Round(($v | Measure-Object -Average).Average, 1) }
  if ($q -eq 'max') { return $v[-1] }
  return $v[[math]::Max(0, [int]([math]::Ceiling($v.Count * $q)) - 1)]
}

$medidas = [ordered]@{
  'CPU do servidor, média (% de 1 núcleo)' = @('srv_cpu', 'med')
  'CPU do servidor, p95'                   = @('srv_cpu', 0.95)
  'Thread mais pesada do servidor, máx (%)' = @('srv_thread_max', 'max')
  'Upload com carga, média (kbps)'         = @('upload_kbps', 'med')
  'Upload com carga, p95 (kbps)'           = @('upload_kbps', 0.95)
  'Ping internet com carga, média (ms)'    = @('ping_internet', 'med')
  'Ping internet com carga, p95 (ms)'      = @('ping_internet', 0.95)
  'Núcleo mais carregado, média (%)'       = @('nucleo_max', 'med')
  'RAM livre, média (MB)'                  = @('ram_livre_mb', 'med')
}
# A coleta anterior passa pelo mesmo corte de carga.
$ant = @()
if ($Comparar) { $ant = @(Import-Csv $Comparar -Encoding UTF8 | Where-Object { [double]$_.upload_kbps -gt 1500 }) }
function Nome($a) { if ((Split-Path $a -Leaf) -match '^(\d{4})-(\d\d)-(\d\d)_(\d\d)(\d\d)') { "$($matches[3])/$($matches[2]) $($matches[4]):$($matches[5])" } else { 'coleta' } }
"Coleta: $(Split-Path $Arquivo -Leaf)  ($($d.Count) amostras, $($c.Count) com carga, $($d[0].hora)–$($d[-1].hora))"
''
$t1 = '-'; if ($ant.Count) { $t1 = Nome $Comparar }
'{0,-42} {1,12} {2,12}' -f 'Métrica (segundos com carga)', $t1, (Nome $Arquivo)
foreach ($k in $medidas.Keys) { $m = $medidas[$k]; $a = '-'; if ($ant.Count) { $a = P $ant $m[0] $m[1] }; '{0,-42} {1,12} {2,12}' -f $k, $a, (P $c $m[0] $m[1]) }
$perdas = @($c | Where-Object { $_.ping_internet -eq '-1' }).Count
"Perdas de ping à internet com carga: $perdas de $($c.Count)"

# Ping do jogo para cada piloto, no mesmo intervalo (o online.log usa UTC)
$log = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Automobilista 2\log\online.log'
if ((Test-Path $log) -and $c.Count -and (Get-Item $log).LastWriteTime -ge (Get-Item $Arquivo).CreationTime) {
  $ini = ([datetime]$c[0].hora).ToUniversalTime().ToString('HH:mm:ss'); $fim = ([datetime]$c[-1].hora).ToUniversalTime().ToString('HH:mm:ss')
  $rx = '^\[(\d\d:\d\d:\d\d):\d+\].*Ping to member \d+ \(RefId \d+\): (\d+) ms'
  $p = Get-Content $log -Tail 80000 | ForEach-Object { if ($_ -match $rx -and $matches[1] -ge $ini -and $matches[1] -le $fim) { [int]$matches[2] } } | Sort-Object
  if ($p) { "Ping do jogo aos pilotos: mediana $($p[[int]($p.Count/2)]) ms, p95 $($p[[int]($p.Count*0.95)-1]) ms" }
}
