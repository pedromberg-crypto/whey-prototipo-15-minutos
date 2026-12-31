# Roda os testes do protótipo e escreve um relatório. Uso: TESTAR.bat [-Mudou] [-So nome] [-Juntos 8]
# -Mudou: só os testes do que mudou desde o que está no GitHub. Sem nada, roda todos.
# Relatório: producao/testes/resultado.md. Registros e fotos: producao/testes/saida (fora do Git).
param([switch]$Mudou, [string]$So = "", [int]$Juntos = 0, [int]$Janelas = 0)
$raiz = Split-Path $PSScriptRoot
Set-Location $raiz
$v = "Godot_v4.7.2-stable_win64"
$g = @("D:\ferramentas\godot-4.7.2\$v.exe", "$raiz\godot\$v.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $g) { Write-Host "Godot não encontrado. Rode o JOGAR.bat uma vez."; exit 2 }
$nucleos = [Environment]::ProcessorCount
if ($Juntos -le 0) { $Juntos = [Math]::Max(2, [int][Math]::Floor($nucleos / 2)) }      # um por núcleo de verdade
if ($Janelas -le 0) { $Janelas = [Math]::Max(2, [int][Math]::Floor($nucleos / 4)) }
$saida = "$raiz\producao\testes\saida"
New-Item -ItemType Directory -Force "$saida\fotos" | Out-Null

# nome, tipo (regra, robo, janela), argumentos, limite em segundos, o que precisa aparecer no registro
$testes = @(@(
	@("regras-fazenda-completa", "regra", "--script prototipo/regras_completa.gd -- segundos=200", 240, "RUINS 0"),
	@("regras-fabrica", "regra", "--script prototipo/regras.gd -- de=fabrica", 180, "RUINS 0"),
	@("regras-cento", "regra", "--script prototipo/regras.gd -- de=cento", 180, "RUINS 0"),
	@("regras-exporta", "regra", "--script prototipo/regras.gd -- de=exporta", 180, "RUINS 0"),
	@("robo-ordenhadeira", "robo", "de=ordenhadeira ate=60", 700, "Tempo:"),
	@("robo-fabrica", "robo", "de=fabrica ate=60", 500, "Tempo:"),
	@("robo-exporta", "robo", "de=exporta ate=21000 feitas=1", 500, "Tempo:"),
	@("janela-mouse", "janela", "", 240, ""),
	@("janela-junta", "janela", "parte=junta", 240, ""),
	@("janela-cresce", "janela", "parte=cresce", 240, ""),
	@("janela-espera", "janela", "parte=espera", 240, ""),
	@("janela-exporta", "janela", "parte=exporta", 240, ""),
	@("janela-milho", "janela", "parte=milho", 240, ""),
	@("janela-loja", "janela", "parte=loja", 240, "desistir devolve"),
	@("janela-loja-completa", "janela", "parte=loja_completa", 240, "desistir devolve"),
	@("janela-fazenda-completa", "janela", "parte=completa", 300, "COMPLETA pronta")
) | ForEach-Object { [pscustomobject]@{ nome = $_[0]; tipo = $_[1]; args = $_[2]; limite = $_[3]; pede = $_[4]; p = $null; inicio = $null; seg = 0; erro = "" } } | Where-Object { $_.nome -like "*$So*" })      # com @() em volta: um teste só também é uma lista, e tem .Count

# O que cada arquivo pode quebrar. O que não está na lista, como jogo.gd e linhas.gd, é usado por todos: roda tudo.
$pulados = @()
if ($Mudou) {
	$mapa = @(
		@("^(producao|godot|\.github)/|\.(md|bat|txt|py)$|^prototipo/(opcoes_|acabamento)|^modelos/fazenda/(opcoes|acabamento)/", ""),
		@("^prototipo/(loja|icones)", "loja"),
		@("^prototipo/(completa|maquinas|regras_completa)\.gd", "fazenda-completa|loja-completa"),
		@("^prototipo/exporta\.gd", "exporta"),
		@("^prototipo/milho\.gd", "milho|exporta"),
		@("^prototipo/regras\.gd", "^regras-(fabrica|cento|exporta)"),
		@("^prototipo/robo\.", "^robo"),
		@("^prototipo/fotos_linhas\.", "^janela"),
		@("^modelos/", "janela-fazenda-completa|janela-junta"))
	$quais = @()
	foreach ($a in @(git -c core.quotepath=off diff --name-only "@{upstream}") + @(git -c core.quotepath=off ls-files --others --exclude-standard)) {
		$m = $mapa | Where-Object { $a -match $_[0] } | Select-Object -First 1
		if (-not $m) { $quais = @("."); Write-Host "$a é usado por todos: roda tudo"; break }
		if ($m[1]) { $quais += $m[1] }
	}
	$pulados = @($testes | Where-Object { $n = $_.nome; -not @($quais | Where-Object { $n -match $_ }).Count } | ForEach-Object { $_.nome })
	$testes = @($testes | Where-Object { $_.nome -notin $pulados })
	Write-Host "Vão rodar: $(if ($testes) { $testes.nome -join ', ' } else { 'só a conferência do código' })"
}

function Read-Registro($n) { if (Test-Path "$saida\$n.log") { (New-Object IO.StreamReader ([IO.File]::Open("$saida\$n.log", "Open", "Read", "ReadWrite"))).ReadToEnd() } else { "" } }

function Start-Teste($t) {
	$fim = switch ($t.tipo) {
		"regra" { "--headless --fixed-fps 60 --path . " + $t.args }
		"robo" { "--headless --fixed-fps 60 --path . prototipo/robo.tscn -- " + $t.args }
		"janela" { "--fixed-fps 60 --disable-vsync --path . prototipo/fotos_linhas.tscn -- `"pasta=" + ($saida -replace "\\", "/") + "/fotos`" " + $t.args }
	}
	Remove-Item "$saida\$($t.nome).log" -ErrorAction SilentlyContinue
	# minimizada, a janela não desenha em alguns computadores, e o teste espera a foto para sempre
	$modo = if ($t.tipo -eq "janela") { "Normal" } else { "Minimized" }
	$t.inicio = Get-Date
	$t.p = Start-Process $g -ArgumentList "--log-file `"$saida\$($t.nome).log`" $fim" -PassThru -WindowStyle $modo
	$null = $t.p.Handle      # sem isto o código de saída se perde
}

# primeiro, o código precisa compilar
$p = Start-Process $g -ArgumentList "--log-file `"$saida\compila.log`" --headless --path . --import" -PassThru -WindowStyle Hidden
$null = $p.Handle
if (-not $p.WaitForExit(600000)) { $p.Kill() }
if ((Read-Registro "compila") -match "SCRIPT ERROR|Parse Error") { Write-Host "NÃO COMPILA. Veja $saida\compila.log"; $naocompila = 1; $testes | ForEach-Object { $_.erro = "o código não compila" } }
else {
	$fila = New-Object System.Collections.ArrayList
	$testes | Sort-Object limite -Descending | ForEach-Object { [void]$fila.Add($_) }
	$rodando = @()
	while ($fila.Count -or $rodando.Count) {
		foreach ($t in @($fila)) {
			$jan = @($rodando | Where-Object { $_.tipo -eq "janela" }).Count
			if ($rodando.Count -lt $Juntos -and ($t.tipo -ne "janela" -or $jan -lt $Janelas)) { Start-Teste $t; $rodando += $t; $fila.Remove($t) }
		}
		Start-Sleep -Milliseconds 100
		foreach ($t in @($rodando)) {
			$t.seg = [int]((Get-Date) - $t.inicio).TotalSeconds
			if ($t.p.HasExited) {
				$l = Read-Registro $t.nome
				if ($l -match "SCRIPT ERROR|Parse Error") { $t.erro = "erro de código" }
				elseif ($l -match "(?m)^RUIM|TRAVOU") { $t.erro = ([regex]::Match($l, "(?m)^RUIM.*|.*TRAVOU.*").Value).Trim() }
				elseif ($t.p.ExitCode -ne 0) { $t.erro = "saiu com o código $($t.p.ExitCode)" }
				elseif ($t.pede -and $l -notmatch $t.pede) { $t.erro = "não chegou ao fim" }
			} elseif ($t.seg -gt $t.limite) { $t.p.Kill(); $t.erro = "passou de $($t.limite) s" }
			elseif ($t.seg % 3 -eq 2 -and (Read-Registro $t.nome) -match "Parse Error") { $t.p.Kill(); $t.erro = "o código não compila" }      # sem o script, a janela ficaria aberta até o limite
			else { continue }
			$rodando = @($rodando | Where-Object { $_ -ne $t })
			Write-Host ("{0,-6} {1} ({2} s) {3}" -f $(if ($t.erro) { "FALHOU" } else { "ok" }), $t.nome, $t.seg, $t.erro)
		}
	}
}

$falhas = @($testes | Where-Object { $_.erro })
$sujo = if (git status --porcelain -- prototipo scripts) { ", com mudanças ainda não guardadas" } else { "" }
$r = @("# Resultado dos testes", "", "- **Versão:** $(git rev-parse --short HEAD) da branch $(git branch --show-current)$sujo", "- **Quando:** $(Get-Date -Format 'dd/MM/yyyy HH:mm')", "- **Máquina:** $nucleos núcleos, $Juntos testes ao mesmo tempo", "- **Resultado:** $(if ($naocompila) { "o código não compila" } else { "o código compila, e $($testes.Count - $falhas.Count) de $($testes.Count) testes passaram" })", $(if ($pulados) { "- **Não rodaram, porque nada deles mudou:** $($pulados -join ', ')" } else { "- **Rodaram todos os pedidos**" }), "", "| Teste | Resultado | Segundos | Observação |", "|---|---|---|---|")
$r += $testes | ForEach-Object { "| $($_.nome) | $(if ($_.erro) { '**falhou**' } else { 'passou' }) | $($_.seg) | $($_.erro -replace '\|', '/') |" }
$r += @("", "## Números", "", '```')
foreach ($t in $testes) {
	$ls = @((Read-Registro $t.nome) -split "`r?`n" | Where-Object { $_ -match "^(Tempo|Vendido|Potes|ok    Linha|RUI|PRÉVIA|a conta da|CAMINH|COM A ESTEIRA|SEM,|MUDOU|DOBRO|PRONTO)" })
	if ($ls) { $r += "[$($t.nome)]"; $r += $ls }
}
$r += '```'
foreach ($t in $falhas) {
	$ls = @((Read-Registro $t.nome) -split "`r?`n" | Where-Object { $_ })
	$i = [Array]::FindIndex([string[]]$ls, [Predicate[string]] { param($x) $x -match "SCRIPT ERROR|Parse Error|^RUIM|TRAVOU" })
	$r += @("", "## Falhou: $($t.nome)", "", '```'); $r += $(if ($i -ge 0) { $ls | Select-Object -Skip $i -First 25 } else { $ls | Select-Object -Last 25 }); $r += '```'
}
[IO.File]::WriteAllLines("$raiz\producao\testes\resultado.md", [string[]]$r, (New-Object Text.UTF8Encoding $false))
Write-Host "$($testes.Count - $falhas.Count) de $($testes.Count) passaram. Relatório: producao\testes\resultado.md"
exit ($falhas.Count + [int]$naocompila)
