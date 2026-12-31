# Copiar, colar e links
{: #copy-paste-and-links}

## Copiar e colar
{: #copy-and-paste}

Ctrl-Shift-C copia e Ctrl-Shift-V cola. Ctrl-V também cola, exceto em programas que ocupam a tela inteira, que recebem a
tecla; `{"keybindings": {"AlternatePaste": ""}}` a entrega também ao shell.

Em um terminal, as teclas dele colam, e *Copiar*, com um clique direito ou em Buscar em tudo, copia. O ttb entrega o
texto ao terminal por OSC 52, que alguns terminais só aceitam quando as configurações deles permitem.

- Arraste para selecionar. Um clique duplo pega uma palavra, e com ela um endereço ou caminho inteiro, ou o que está
  entre parênteses ou aspas. Segure o último clique e arraste, e a seleção segue por palavras, ou por linhas após três
  cliques.
- Quando um programa como o `htop` está com o mouse, segure Shift para selecionar mesmo assim.
- Puxar além da borda do painel o faz rolar.
- *Copiar ao selecionar* nas configurações copia assim que você solta o botão.

Com `copy_join_wrapped`, copiar do Claude Code junta os parágrafos que ele quebrou na borda do painel, e Ctrl-Alt-C os
copia como exibidos.

## Cópias feitas por programas
{: #copies-made-by-programs}

Um programa neste computador pode pôr texto e imagens na área de transferência, como em outros terminais. *Programas
podem copiar* nas configurações desliga isso. Um programa em outra máquina
[precisa de permissão antes](remote-files.md#copying-from-there).

## Ver o que um agente fez
{: #see-what-an-agent-made}

Um agente de código termina com um caminho: a captura de tela que fez, o relatório ou a página que escreveu. Segure Ctrl e
clique nesse caminho, e o arquivo abre ao lado do terminal: uma imagem como imagem, código no editor, uma pasta em
*Arquivos*. Ctrl-O mostra [Markdown e diagramas](files.md#markdown-and-diagrams) formatados.

![Um agente escreveu o caminho de uma captura de tela no terminal à esquerda. A imagem está aberta ao lado, com Baixar no título.](../assets/manual/made-wide-light.webp "Ctrl-clique no caminho, e a captura de tela aparece. Baixar fica no título.")

Funciona do mesmo jeito em `ssh` e em um [espaço de trabalho remoto](remote-workspaces.md): o arquivo vem da máquina em
que o agente roda. *Baixar*, no título, o põe em `~/Downloads` deste computador, e nunca substitui um arquivo que já está
lá. O botão direito em uma imagem tem também *Copiar a imagem*.

## Endereços e caminhos
{: #addresses-and-paths}

Na janela, um caminho ou endereço que leva a algum lugar ganha pontos discretos embaixo quando o ponteiro para sobre
ele. Segure Ctrl para vê-lo sublinhado e clique para abri-lo. Um caminho que um programa quebrou em várias linhas também
abre, se o caminho emendado existir. `file:12:5` abre naquela linha e coluna. Em
`S=/tmp/a.txt; go`, o caminho abre. Uma pasta abre em *Arquivos*, mesmo fora do espaço de trabalho.

Um caminho é contado a partir da pasta do painel e da raiz do repositório dela. Agentes muitas vezes trabalham em outro
lugar, então um caminho com pasta que não está em nenhuma das duas é procurado: nas pastas acima, depois dentro da pasta
e do repositório, depois nas pastas ao lado do repositório. O lugar onde foi encontrado fica lembrado para o painel. No
WSL, `/mnt/c/…` e `C:\…` são tratados como o mesmo lugar.

Um clique direito em um caminho ou endereço tem *Abrir*, *Abrir com o app padrão*, *Mostrar no gerenciador de arquivos*
e *Copiar caminho*, ou *Abrir link* e *Copiar link*.

*Ctrl-clique abre arquivos com* nas configurações, *Terminal*, escolhe entre o editor do ttb, o programa do sistema e um
comando seu, como `code --goto {path}:{line}:{column}`.

Se um caminho não abre, nenhum arquivo com esse nome foi encontrado a partir das pastas acima. Vá até a pasta com `cd`,
ou faça o programa mostrar o caminho inteiro.

Os sublinhados são desenhados como os programas pedem: duplos, ondulados, pontilhados ou tracejados, e com cor própria.
