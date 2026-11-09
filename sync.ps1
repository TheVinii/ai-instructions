<#
.SYNOPSIS
Sincroniza as orientações globais e as skills do Claude e do Codex com este repositório.

.DESCRIPTION
Padrão (máquina -> repo): copia ~/.claude/CLAUDE.md, ~/.codex/AGENTS.md e as skills
das duas ferramentas para o repositório. Skills apagadas na máquina também saem do repo.

-Restore (repo -> máquina): copia do repositório para a máquina. Antes de sobrescrever,
guarda uma cópia do que existia em .backup\<data-hora>. Não apaga skills locais extras.

.EXAMPLE
.\sync.ps1                  # só copia e mostra o que mudou
.\sync.ps1 -Commit          # copia e cria um commit
.\sync.ps1 -Commit -Push    # copia, cria commit e envia ao GitHub
.\sync.ps1 -Restore         # traz do repositório para a máquina
#>
param(
    [switch]$Restore,
    [switch]$Commit,
    [switch]$Push,
    [string]$Message = "Sync instructions and skills"
)

$ErrorActionPreference = 'Stop'
$Repo = $PSScriptRoot
$UserHome = $env:USERPROFILE

$Tools = @(
    @{ Name = 'claude'; Root = (Join-Path $UserHome '.claude'); File = 'CLAUDE.md' },
    @{ Name = 'codex';  Root = (Join-Path $UserHome '.codex');  File = 'AGENTS.md' }
)

# Skills que ficam fora do repo: de terceiros, gerenciadas pela nuvem ou internas.
$Exclude = @('impeccable', 'synced')

function Get-SkillNames([string]$Dir) {
    if (-not (Test-Path $Dir)) { return @() }
    Get-ChildItem -Path $Dir -Directory |
        Where-Object { -not $_.Name.StartsWith('.') -and $Exclude -notcontains $_.Name } |
        ForEach-Object { $_.Name }
}

function Copy-Mirror([string]$From, [string]$To) {
    $null = robocopy $From $To /MIR /XD __pycache__ /NFL /NDL /NJH /NJS /NP /R:1 /W:1
    if ($LASTEXITCODE -ge 8) { throw "Falha ao copiar ($LASTEXITCODE): $From -> $To" }
    $global:LASTEXITCODE = 0
}

if ($Restore -and ($Commit -or $Push)) { throw "-Restore não combina com -Commit ou -Push." }
if ($Push -and -not $Commit) { throw "-Push precisa de -Commit." }

if ($Restore) {
    $Backup = Join-Path $Repo (".backup\" + (Get-Date -Format 'yyyyMMdd-HHmmss'))

    foreach ($t in $Tools) {
        $repoTool = Join-Path $Repo $t.Name
        $localFile = Join-Path $t.Root $t.File
        $bk = Join-Path $Backup $t.Name

        if (Test-Path $localFile) {
            New-Item -ItemType Directory -Force -Path $bk | Out-Null
            Copy-Item $localFile $bk
        }
        Copy-Item (Join-Path $repoTool $t.File) $localFile -Force

        foreach ($s in (Get-SkillNames (Join-Path $repoTool 'skills'))) {
            $local = Join-Path $t.Root "skills\$s"
            if (Test-Path $local) { Copy-Mirror $local (Join-Path $bk "skills\$s") }
            Copy-Mirror (Join-Path $repoTool "skills\$s") $local
        }
    }
    Write-Host "Restaurado na máquina. Cópia anterior em: $Backup"
    return
}

# Máquina -> repo
foreach ($t in $Tools) {
    $repoTool = Join-Path $Repo $t.Name
    $repoSkills = Join-Path $repoTool 'skills'
    New-Item -ItemType Directory -Force -Path $repoSkills | Out-Null

    Copy-Item (Join-Path $t.Root $t.File) (Join-Path $repoTool $t.File) -Force

    $names = @(Get-SkillNames (Join-Path $t.Root 'skills'))
    foreach ($s in $names) {
        Copy-Mirror (Join-Path $t.Root "skills\$s") (Join-Path $repoSkills $s)
    }
    # Skill apagada na máquina sai do repo também.
    foreach ($old in (Get-SkillNames $repoSkills)) {
        if ($names -notcontains $old) { Remove-Item -Recurse -Force (Join-Path $repoSkills $old) }
    }
}

$a = Get-FileHash (Join-Path $Repo 'claude\CLAUDE.md')
$b = Get-FileHash (Join-Path $Repo 'codex\AGENTS.md')
if ($a.Hash -ne $b.Hash) { Write-Warning "CLAUDE.md e AGENTS.md estão diferentes. Eles deveriam ser iguais." }

git -C $Repo add -A
$changes = git -C $Repo status --short
if (-not $changes) { Write-Host "Nada mudou."; return }

Write-Host "Mudanças:"
$changes | ForEach-Object { Write-Host "  $_" }

if ($Commit) {
    git -C $Repo commit -q -m $Message
    if ($LASTEXITCODE -ne 0) { throw "Falha no commit." }
    Write-Host "Commit criado."
    if ($Push) {
        git -C $Repo push
        if ($LASTEXITCODE -ne 0) { throw "Falha no push." }
        Write-Host "Enviado ao GitHub."
    }
} else {
    Write-Host "Use -Commit para salvar e -Commit -Push para enviar ao GitHub."
}
