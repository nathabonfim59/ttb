# Visão geral
{: #overview}

O ttb é um terminal cujos shells vivem em um servidor próprio. Uma janela, um terminal ou o navegador de um celular os
mostram. Feche qualquer um deles, e os shells continuam; abra de novo, e você está onde parou.

Este manual tem seis partes. Está chegando agora? [Instale o ttb](install.md) e siga os
[primeiros passos](first-steps.md): dez minutos.

## Como as partes se encaixam
{: #how-it-fits-together}

- **O servidor** roda em segundo plano e é o dono de todos os shells. O ttb o inicia sozinho quando precisa dele.
- **Um espaço de trabalho** é um conjunto de abas, por exemplo um para cada projeto ou um para tudo. Uma janela mostra
  um espaço de trabalho.
- **Uma aba** tem um ou mais **painéis**, lado a lado ou um abaixo do outro. Cada painel é um shell.
- **A janela** (`ttb window`) e **o terminal** (`ttb`) mostram o mesmo espaço de trabalho. A janela tem atalhos
  próprios; o terminal tem Ctrl-B e uma tecla.
- **O painel lateral**, à direita, mostra os arquivos, as alterações e a página do GitHub do repositório em que o painel
  está.

![A janela com abas de dois repositórios na barra lateral e um shell à direita.](../assets/manual/tabs-light.webp "As abas ficam sob seu repositório. Os pontos e as letras são agentes, e o fim da linha de status, à direita, diz quem precisa de você.")

## O que sobrevive a quê
{: #what-outlives-what}

| Quando | Seus programas | Abas, divisões, pastas |
|---|---|---|
| você fecha a janela ou o terminal | continuam | ficam |
| a conexão com outra máquina cai | continuam lá | ficam |
| o ttb se atualiza, no Linux e no macOS | continuam | ficam |
| o servidor termina, o computador trava ou reinicia | terminam | voltam, com o que estava nas telas |

No último caso, cada painel recebe um shell novo na pasta antiga, e os agentes de código continuam a sessão quando o ttb
a conhece. O que estava na tela volta, até 2.000 linhas. Isso é gravado a cada cinco segundos.

## Onde encontrar o quê
{: #where-to-find-what}

- **Começar:** [Instalação](install.md), [No macOS](macos.md), [No Windows](windows.md) e os
  [primeiros passos](first-steps.md).
- **A janela:** [abas e painéis](tabs.md), [a barra lateral](sidebar.md), como [encontrar qualquer coisa](search.md),
  [o prompt](prompt.md), e [cópia e links](copy.md).
- **Arquivos e código:** [o painel lateral](panel.md), [arquivos](files.md), [o editor](editor.md) ou o seu próprio
  [Neovim](neovim.md), [alterações](changes.md) no git, e o [GitHub](github.md).
- **Agentes:** [rodá-los](agents.md), [ver quem precisa de você](inbox.md), obter o [status exato](hooks.md), dar a cada
  tarefa [um checkout](worktrees.md), e deixar agentes e scripts [usarem o ttb](scripts.md).
- **Outras máquinas:** [conectar](remote.md), [copiar arquivos](remote-files.md), [encaminhar portas](ports.md), manter
  [shells do outro lado](remote-workspaces.md), e usar [no celular](phone.md).
- **Referência:** [teclas](keys.md), [configurações](settings.md) com [a lista de todas](all-settings.md),
  [temas](themes.md), [comandos](commands.md), [atualização](update.md), e
  [o que fazer quando não funciona](problems.md).
