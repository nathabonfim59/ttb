# Status e hooks
{: #status-and-hooks}

Sem nenhuma configuração, o status vem do que um agente mostra: o indicador de atividade, a linha “esc to interrupt” e
os menus com que ele pergunta. Uma barra de progresso que ele informa (OSC 9;4) conta como trabalho. É um bom palpite,
não mais que isso. Para um status exato, faça com que eles o informem:

```sh
ttb hooks install          # Claude Code
ttb hooks install codex    # um outro
ttb hooks install all      # todos os que ele encontrar
ttb hooks remove all
ttb hooks ls               # instalados, desatualizados ou ausentes
```

*Hooks de agentes…* nas configurações faz o mesmo. Em uma janela para outra máquina, e com `ttb -m HOST hooks`, trata-se
dos agentes de lá. *Desatualizados* quer dizer que esta versão do ttb grava hooks diferentes dos que estão no arquivo.

Isso acrescenta entradas ao arquivo de configurações do próprio agente e deixa o que já está lá. Pi, Oh My Pi e OpenCode
recebem em vez disso um pequeno arquivo de extensão. Codex e TraeCode pedem que você confie nos novos hooks antes de
rodá-los.

Um agente que já está rodando pode não vê-los: inicie-o de novo.

## Verificar se funciona
{: #check-that-it-works}

```sh
ttb hooks ls       # instalado, desatualizado ou ausente, para cada agente
ttb agents         # o que cada agente em execução está fazendo agora
```

`ttb agents` diz a quais agentes faltam hooks. Se o status não muda embora eles estejam instalados:

- O agente precisa rodar em um painel do ttb. Em outro lugar os hooks não fazem nada.
- *is not plain JSON, so I left it alone*: as configurações do agente têm comentários ou um erro. O ttb não mexe em um
  arquivo assim. Corrija-o, ou acrescente o hook à mão.
- `outdated`: rode `ttb hooks install` com o nome do agente de novo.

## Quais agentes
{: #which-agents}

| Agentes | |
| --- | --- |
| Claude Code, Codex, Gemini, Qwen, Droid, Cursor, Copilot, Kimi, Vibe, Grok, Goose, Qoder, Qoder CN, CodeBuddy, Auggie, Crush, Antigravity, Pi, Oh My Pi, OpenCode 1, TraeCode, Empryo, Muse, jcode, Prime Agent até 0.9 | têm hooks |
| Aider, Amp, Hermes, Prime Agent a partir de 0.10 | status pela tela |

Os hooks do Claude Code, Codex, Gemini, Qwen, Copilot, Kimi, Vibe, Goose, CodeBuddy, Crush, Pi, OpenCode, jcode, Empryo,
Muse e Prime Agent 0.9 foram testados com os programas reais, assim como a retomada das sessões deles; os outros exigem
uma conta e foram escritos a partir da documentação. O OpenCode instala um pacote próprio na primeira vez em que tem um
plugin, então o início seguinte dele é lento.

## Agentes com particularidades
{: #agents-with-peculiarities}

- **jcode** recebe uma linha para cada evento na tabela `[hooks]` do `config.toml` dele, ao lado dos comandos que você
  tem lá. Ele roda os hooks de todas as sessões a partir de um só servidor, que não diz em que terminal elas estão. O
  ttb encontra o painel pela sessão e pela pasta. Quando não dá para distinguir duas novas na mesma pasta, o status
  delas é lido da tela.
- **Muse** limpa o ambiente dos hooks dele, então eles procuram o painel no ambiente do próprio Muse.
- **Empryo** é instruído por `EMPRYO_HOOK_ENV` a passar adiante as variáveis do ttb. Ele também roda os hooks do Claude
  Code, do Codex e do Copilot; o que eles informam conta como sendo do Empryo.
- **Prime Agent** documenta extensões para a 0.9. Não há nada sobre elas na documentação da 0.10, que foi reescrita do
  zero.

## Notificações suas
{: #notifications-of-your-own}

Qualquer programa pode mandar um aviso escrevendo-o na tela. Ele aparece como o de um agente:

```sh
printf '\033]777;notify;Backup;It is done\007'
```
