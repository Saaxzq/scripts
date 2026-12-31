<#
  Organizar-Arquivos.ps1
  Organiza os arquivos soltos da Área de Trabalho, Downloads e Documentos
  em pastas por tipo, criadas dentro de cada um desses lugares.

  - Só mexe em arquivos que estão "soltos" (não entra em pastas que já existem).
  - Não move atalhos (.lnk / .url) nem arquivos de sistema (desktop.ini).
  - Se já existir um arquivo com o mesmo nome no destino, renomeia para "nome (2).ext".
  - Salva um registro de tudo que foi movido, para poder desfazer depois.

  Uso:
    .\Organizar-Arquivos.ps1 -Simular   -> só mostra o que faria, sem mover nada
    .\Organizar-Arquivos.ps1            -> organiza de verdade
#>

param(
    [switch]$Simular
)

# ---------- Pastas que serão organizadas ----------
# (GetFolderPath encontra a pasta certa mesmo se estiver no OneDrive)
$locais = @(
    [Environment]::GetFolderPath('Desktop'),
    (Join-Path $env:USERPROFILE 'Downloads'),
    [Environment]::GetFolderPath('MyDocuments')
)

# ---------- Para onde vai cada tipo de arquivo ----------
$categorias = [ordered]@{
    'Imagens'       = @('.jpg','.jpeg','.png','.gif','.bmp','.webp','.svg','.ico','.heic','.tif','.tiff','.psd','.jfif')
    'Vídeos'        = @('.mp4','.mkv','.avi','.mov','.wmv','.flv','.webm','.m4v')
    'Músicas'       = @('.mp3','.wav','.flac','.aac','.ogg','.m4a','.wma')
    'Documentos'    = @('.pdf','.doc','.docx','.odt','.rtf')
    'Planilhas'     = @('.xls','.xlsx','.xlsm','.ods','.csv')
    'Apresentações' = @('.ppt','.pptx','.odp')
    'Textos'        = @('.txt','.md','.log')
    'Compactados'   = @('.zip','.rar','.7z','.tar','.gz')
    'Instaladores'  = @('.exe','.msi')
    'Código'        = @('.py','.js','.ts','.html','.htm','.css','.java','.json','.xml','.sql','.c','.cpp','.cs','.bat','.ps1','.sh','.lua')
}

# Arquivos que nunca devem ser movidos
$ignorarExtensoes = @('.lnk','.url','.ini','.tmp','.crdownload','.part')
$ignorarNomes     = @('desktop.ini','thumbs.db')

function Get-Categoria([string]$extensao) {
    foreach ($nome in $categorias.Keys) {
        if ($categorias[$nome] -contains $extensao) { return $nome }
    }
    return 'Outros'
}

function Get-DestinoLivre([string]$pasta, [string]$arquivo) {
    $destino = Join-Path $pasta $arquivo
    if (-not (Test-Path -LiteralPath $destino)) { return $destino }
    $base = [IO.Path]::GetFileNameWithoutExtension($arquivo)
    $ext  = [IO.Path]::GetExtension($arquivo)
    $n = 2
    do {
        $destino = Join-Path $pasta "$base ($n)$ext"
        $n++
    } while (Test-Path -LiteralPath $destino)
    return $destino
}

# ---------- Registro (para poder desfazer) ----------
$pastaLog = Join-Path $env:USERPROFILE 'OrganizadorDeArquivos_Registros'
if (-not $Simular -and -not (Test-Path $pastaLog)) {
    New-Item -ItemType Directory -Path $pastaLog | Out-Null
}
$arquivoLog = Join-Path $pastaLog ("movidos_{0}.csv" -f (Get-Date -Format 'yyyy-MM-dd_HH-mm-ss'))
$registro = New-Object System.Collections.Generic.List[object]

$total = 0
$esteScript = $MyInvocation.MyCommand.Path

Write-Host ""
if ($Simular) {
    Write-Host "=== MODO SIMULAÇÃO: nada será movido ===" -ForegroundColor Yellow
} else {
    Write-Host "=== Organizando arquivos ===" -ForegroundColor Cyan
}

foreach ($local in $locais) {
    if (-not (Test-Path -LiteralPath $local)) { continue }

    Write-Host "`n$local" -ForegroundColor Green

    $arquivos = Get-ChildItem -LiteralPath $local -File -Force -ErrorAction SilentlyContinue |
        Where-Object {
            -not ($_.Attributes -band [IO.FileAttributes]::Hidden) -and
            -not ($_.Attributes -band [IO.FileAttributes]::System) -and
            ($ignorarExtensoes -notcontains $_.Extension.ToLower()) -and
            ($ignorarNomes -notcontains $_.Name.ToLower()) -and
            ($_.FullName -ne $esteScript) -and
            ($_.Name -notlike 'Organizar-Arquivos*') -and
            ($_.Name -notlike 'Desfazer-Organizacao*')
        }

    if (-not $arquivos) {
        Write-Host "  (nenhum arquivo solto)" -ForegroundColor DarkGray
        continue
    }

    foreach ($arq in $arquivos) {
        $categoria = Get-Categoria $arq.Extension.ToLower()
        $pastaDestino = Join-Path $local $categoria

        if ($Simular) {
            Write-Host ("  {0}  ->  {1}\" -f $arq.Name, $categoria)
            $total++
            continue
        }

        try {
            if (-not (Test-Path -LiteralPath $pastaDestino)) {
                New-Item -ItemType Directory -Path $pastaDestino | Out-Null
            }
            $destino = Get-DestinoLivre $pastaDestino $arq.Name
            Move-Item -LiteralPath $arq.FullName -Destination $destino -ErrorAction Stop
            $registro.Add([pscustomobject]@{ Origem = $arq.FullName; Destino = $destino })
            Write-Host ("  {0}  ->  {1}\" -f $arq.Name, $categoria)
            $total++
        }
        catch {
            Write-Host ("  ERRO ao mover {0}: {1}" -f $arq.Name, $_.Exception.Message) -ForegroundColor Red
        }
    }
}

Write-Host ""
if ($Simular) {
    Write-Host "$total arquivo(s) seriam organizados. Rode sem -Simular para mover de verdade." -ForegroundColor Yellow
} else {
    if ($registro.Count -gt 0) {
        $registro | Export-Csv -LiteralPath $arquivoLog -NoTypeInformation -Encoding UTF8
        Write-Host "$total arquivo(s) organizados!" -ForegroundColor Cyan
        Write-Host "Registro salvo em: $arquivoLog"
        Write-Host "Para desfazer, rode o Desfazer-Organizacao.ps1"
    } else {
        Write-Host "Nada para organizar." -ForegroundColor Cyan
    }
}
