# No Windows
{: #on-windows}

O ttb roda no Windows 10 de 64 bits (1809 ou mais novo) e no Windows 11, em um processador x86-64-v3 (com AVX2, a maioria
desde 2013) ou em arm64, em uma janela própria ou em qualquer terminal.

## Instalação
{: #install}

Cada versão tem o `ttb-VERSION-windows-x86_64-setup.exe`. Ele instala o ttb para a sua conta em
`%LOCALAPPDATA%\Programs\ttb`, com uma entrada no menu Iniciar, e *Aplicativos instalados* o remove. `--to FOLDER` escolhe
outra pasta e `--quiet` não pergunta nada. Ele não é assinado, por isso o Windows pergunta antes de executar um que veio do
navegador.

Em arm64, use os arquivos com `windows-arm64` no nome em vez de `windows-x86_64`.

Ou use o `ttb-VERSION-windows-x86_64.zip`: descompacte-o onde ele deve ficar e rode `setup` uma vez, no PowerShell:

```powershell
$v = 'VERSION'; $f = "ttb-$v-windows-x86_64.zip"; $to = "$env:LOCALAPPDATA\Programs"
curl.exe -fLO "https://github.com/nathabonfim59/ttb/releases/download/v$v/$f"
curl.exe -fLO "https://github.com/nathabonfim59/ttb/releases/download/v$v/SHA256SUMS"
(Get-FileHash $f).Hash.ToLower() + "  $f"; Select-String $f SHA256SUMS     # os dois devem mostrar o mesmo
mkdir -Force $to; tar.exe -xf $f -C $to
Rename-Item "$to\ttb-$v" ttb
& "$to\ttb\ttb.exe" setup
```

`setup` põe o ttb no menu Iniciar, nos aplicativos instalados e no seu `PATH`, só para a sua conta. Com `--explorer`, as
pastas também ganham *Open in ttb* no menu; `ttb --register-explorer-menu` e `--unregister-explorer-menu` fazem só isso. Os
programas não são assinados, por isso o Windows pode perguntar antes de executar um zip que veio do navegador.

São dois programas: `ttb.exe`, para terminais, e `ttbw.exe`, que abre a janela sem um console.

**Portátil.** Com uma pasta chamada `data` ao lado do `ttb.exe`, configurações, layout e logs ficam nela.

Vale a pena ter o [Git for Windows](https://gitforwindows.org): alterações, branches, worktrees, a busca nos arquivos e a
cópia de arquivos de e para outras máquinas usam os programas dele.

## Shells
{: #shells}

Painéis novos iniciam o PowerShell 7 quando ele existe; senão, o Windows PowerShell. *Nova aba* com outro shell, em *Buscar
em tudo*, também oferece o Prompt de Comando, o Git Bash, o nushell e cada distribuição do WSL. Para iniciar sempre outro:

```json
{ "shell": { "program": "cmd" } }
```

Prompts, pastas, sugestões e conclusão funcionam como nos outros sistemas no PowerShell, no Git Bash e dentro do WSL. O
Prompt de Comando só informa a pasta.

## Linux dentro do Windows
{: #linux-inside-windows}

Cada distribuição do WSL é uma máquina de nome `wsl:NAME`, sem `ssh`. Depois de

```powershell
ttb machine install wsl:Ubuntu
```

*Novo espaço de trabalho em wsl:Ubuntu* mantém shells rodando lá dentro, com os arquivos, as alterações e os agentes daquele
lado. `ttb -m wsl:Ubuntu ls` e os outros comandos também funcionam. O programa para isso vem no zip.

## O que é diferente
{: #what-is-different}

- As teclas são as da [tabela](using.md), exceto *Nova aba de agente* em Ctrl-Alt-Shift-Insert e *Copiar como exibido* em
  Ctrl-Alt-Insert: com AltGr, letras com Ctrl-Alt digitam sinais em muitos teclados.
- `window_backdrop` diz o que aparece através de uma janela que [não é opaca](settings.md): `mica`, `mica-alt`, `acrylic`,
  `blur` ou `off`. Os três primeiros precisam do Windows 11.
- As senhas vão para o Gerenciador de Credenciais.
- O ttb usa o `ssh` do próprio Windows, também quando é iniciado pelo shell do Git, onde o que vem com o Git tem a
  preferência e de vez em quando trava. Só quando `SSH_AUTH_SOCK` indica um agente do Git ele fica com esse, e o ttb o
  inicia de novo quando ele para de responder.
- O `ssh` do Windows não consegue compartilhar uma conexão, então uma aba, os arquivos dela e cada porta encaminhada se
  autenticam por conta própria. Com chaves, com o agente e com as senhas que o ttb guarda, isso passa despercebido.
- Os scripts de preparação de worktrees rodam no `sh` do Git.
- As configurações ficam em `%APPDATA%\ttb`; layout, telas salvas e logs, em `%LOCALAPPDATA%\ttb`.
- Ele usa Cascadia Mono, ou Consolas, a menos que as configurações indiquem uma fonte. A fonte de emoji do Windows não tem
  bandeiras.

## Atualização
{: #update}

Como nos [outros sistemas](install.md#update). O Windows não solta um programa em execução, então os antigos ficam ao lado
dos novos como `.ttb-old-…` até uma atualização posterior.

## Remoção
{: #remove}

`ttb hooks remove all`, `ttb server stop`, `ttb setup --remove`, depois apague a pasta e as duas citadas acima. Com o
instalador, use *Aplicativos instalados* nas configurações do Windows, que deixa essas duas.

## Compilação
{: #build}

O Blood compila no Linux e o resultado é ligado no Windows. Com Blood 0.0.23 e LLVM 19 no Linux:

```sh
BLOOD_CC=clang-19 scripts/windows-objects.sh objects
```

Depois, no Windows, com LLVM e as ferramentas de build do C++, `scripts/windows-link.ps1 objects bin`.
