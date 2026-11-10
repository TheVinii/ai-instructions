# AI instructions

Orientações globais e skills usadas pelo Claude Code e pelo Codex.

| No repositório | Na máquina |
|---|---|
| `claude/CLAUDE.md` | `~/.claude/CLAUDE.md` |
| `claude/skills/` | `~/.claude/skills/` |
| `codex/AGENTS.md` | `~/.codex/AGENTS.md` |
| `codex/skills/` | `~/.codex/skills/` |

`CLAUDE.md` e `AGENTS.md` devem ter o mesmo conteúdo. Ao mudar um, mude o outro.

As skills `impeccable` (de terceiros) e `synced` (gerenciada pela nuvem do Claude) ficam de fora, assim como pastas internas que começam com ponto (`.system`, `.trash`).

## Instalar à parte

Itens que este repo não guarda. Numa máquina nova, instale assim:

| Item | Onde fica | Como instalar |
|---|---|---|
| Skill `impeccable` (v4.8.2, de terceiros) | `~/.claude/skills/impeccable/` | Siga as instruções em https://impeccable.style. As versões ficam em https://github.com/pbakaus/impeccable/releases. Para atualizar uma instalação existente, use `npx impeccable update`. |
| Agentes do impeccable: `impeccable-asset-producer`, `impeccable-documenter`, `impeccable-finish-reviewer`, `impeccable-manual-edit-applier` | `~/.claude/agents/` | Vêm junto com o impeccable. Confira se os 4 arquivos `.md` apareceram nessa pasta depois de instalar. |
| Skills `synced` (Claude) | `~/.claude/skills/synced/` | Nada a fazer. Voltam sozinhas quando você entra no Claude Code com a mesma conta do claude.ai. |
| Skills `.system` (Codex): `imagegen`, `openai-docs`, `review-agent`, `skill-creator`, `skill-installer` | `~/.codex/skills/.system/` | Nada a fazer. Vêm junto com o Codex. |
| Plugin `superpowers` (v7.0.0) | `~/.claude/plugins/` | No Claude Code, rode `/plugin install superpowers@claude-plugins-official`. |

## Sincronizar

No PowerShell, dentro desta pasta:

```powershell
.\sync.ps1                  # copia da máquina para o repo e mostra o que mudou
.\sync.ps1 -Commit          # ... e cria um commit
.\sync.ps1 -Commit -Push    # ... e envia ao GitHub
.\sync.ps1 -Restore         # copia do repo para a máquina (guarda backup em .backup\)
```

Se o PowerShell bloquear o script, rode uma vez:

```powershell
powershell -ExecutionPolicy Bypass -File .\sync.ps1
```
