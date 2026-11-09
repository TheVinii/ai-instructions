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
