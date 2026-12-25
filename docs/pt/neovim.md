# Neovim
{: #neovim}

*Editar arquivos com o seu Neovim* em Configurações, Editor (`editor_neovim`) põe o seu próprio Neovim no lugar do texto
do editor, com seu `init.lua`, seus plugins e suas teclas, no terminal e na janela. Ele precisa do Neovim 0.10 ou mais
novo no computador que mostra o ttb. Ele é procurado no `PATH`, depois onde os gerenciadores de pacotes o põem:
Homebrew, MacPorts, Nix, Snap, `bob` e `~/.local/bin`; no Windows, `Program Files\Neovim`,
`AppData\Local\Programs\Neovim`, Scoop e Chocolatey.

![O Neovim na janela com dois arquivos lado a lado, três linhas selecionadas em um deles.](../assets/manual/neovim-light.webp "Seu próprio Neovim no lugar do editor, aqui com dois arquivos lado a lado.")

## Ligar
{: #switch-it-on}

1. Confira a versão: `nvim --version` precisa dizer 0.10 ou mais novo.
2. Abra as configurações, vá a *Editor* e ligue *Editar arquivos com o seu Neovim*.
3. Abra um arquivo pelo painel lateral. Agora ele está no Neovim.

Para ter o editor do ttb de volta, desligue de novo. Seus arquivos são os mesmos nos dois.

## O que é igual e o que não é
{: #what-is-the-same-and-what-isnt}

- **Arquivos:** os nomes no topo continuam lá, e `●` marca os não salvos. Um arquivo aberto de qualquer lugar do ttb
  abre ali, na linha dele; `:e` acrescenta um nome, e `:q`, `:wq` e `:bd` tiram um. `:qa` fecha todos. `:q` não perde
  texto não salvo; `:q!` perde.
- **Teclas:** todas são do Neovim, exceto os atalhos da janela (*Atalhos* nas configurações os mostra e muda) e Ctrl-B
  no terminal: pressione-o duas vezes para o do Neovim. Ctrl-S salva, a menos que você tenha dado outro sentido a ele.
  Na janela, ele distingue teclas que um terminal não consegue distinguir, como Ctrl-I e Tab.
- **O resto do ttb** funciona com o texto dele: *Ir para a linha…*, *Substituir…*, comentários, ordenação e as outras
  ações de *Buscar em tudo*, e passar uma seleção a um agente. `u` as desfaz.
- **Área de transferência:** `"+` e `"*` são a área de transferência da janela. O Neovim a usa para tudo com
  `vim.o.clipboard = "unnamedplus"`.
- **Arquivos em outras máquinas** são lidos e salvos pelo ttb, então não precisam de um Neovim lá. Servidores de
  linguagem e outros programas que o Neovim inicia não os veem.
- **Servidores de linguagem** são os que você configurou no Neovim. O ttb não inicia nenhum para ele.
- **Texto não salvo:** se o Neovim terminar sozinho, o que você digitou está no editor do próprio ttb, não salvo;
  *Iniciar o Neovim de novo* está em *Buscar em tudo*. Se o ttb for fechado ou morto, o arquivo de swap do Neovim tem o
  texto, e abrir o arquivo pergunta se é para recuperá-lo. Para arquivos em outras máquinas não há arquivo de swap.
- **Fora do Neovim:** imagens, bytes, alterações e prévias são mostrados pelo ttb como antes. Vários cursores e *Editor
  em duas metades* são do nosso editor; ali, Ctrl-\ é do Neovim, que tem suas próprias janelas (`:vsplit`).

## Quando ele não inicia
{: #when-it-doesnt-start}

O ttb diz o motivo na linha de status e abre o arquivo no próprio editor. Os motivos comuns são um Neovim mais antigo
que 0.10, ou um que não está onde o ttb procura: nesse caso, ponha um link para ele em `~/.local/bin`. Se o motivo for
um plugin, `nvim --clean` em um shell diz se o Neovim em si funciona.
