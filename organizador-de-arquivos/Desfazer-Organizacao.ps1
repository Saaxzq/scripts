<#
  Desfazer-Organizacao.ps1
  Devolve os arquivos para onde estavam, usando o último registro
  criado pelo Organizar-Arquivos.ps1.
#>

$pastaLog = Join-Path $env:USERPROFILE 'OrganizadorDeArquivos_Registros'
$ultimo = Get-ChildItem -LiteralPath $pastaLog -Filter 'movidos_*.csv' -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending | Select-Object -First 1

if (-not $ultimo) {
    Write-Host "Nenhum registro encontrado. Nada para desfazer." -ForegroundColor Yellow
    return
}

Write-Host "Desfazendo a organização de: $($ultimo.Name)" -ForegroundColor Cyan
$itens = Import-Csv -LiteralPath $ultimo.FullName
$ok = 0

foreach ($item in $itens) {
    if (-not (Test-Path -LiteralPath $item.Destino)) {
        Write-Host "  Não encontrado (talvez já movido/apagado): $($item.Destino)" -ForegroundColor DarkGray
        continue
    }
    if (Test-Path -LiteralPath $item.Origem) {
        Write-Host "  Já existe um arquivo em $($item.Origem), pulando." -ForegroundColor Yellow
        continue
    }
    Move-Item -LiteralPath $item.Destino -Destination $item.Origem
    $ok++
}

# Remove as pastas de categoria que ficaram vazias
$itens | ForEach-Object { Split-Path $_.Destino -Parent } | Sort-Object -Unique | ForEach-Object {
    if ((Test-Path -LiteralPath $_) -and -not (Get-ChildItem -LiteralPath $_ -Force)) {
        Remove-Item -LiteralPath $_
    }
}

Rename-Item -LiteralPath $ultimo.FullName -NewName ($ultimo.Name -replace '^movidos_', 'desfeito_')
Write-Host "$ok arquivo(s) devolvidos para o lugar original." -ForegroundColor Cyan
