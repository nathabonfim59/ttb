# Copiar, colar e links
{: #copy-paste-and-links}

## Copiar e colar
{: #copy-and-paste}

Ctrl-Shift-C copia e Ctrl-Shift-V cola. Ctrl-V também cola, exceto em programas que ocupam a tela inteira, que recebem a
tecla; `{"keybindings": {"AlternatePaste": ""}}` a entrega também ao shell.

Em um terminal, as teclas dele colam, e *Copiar*, com um clique direito ou em Buscar em tudo, copia. O ttb entrega o
texto ao terminal por OSC 52, que alguns terminais só aceitam quando as configurações deles permitem.

- Arraste para selecionar. Um clique duplo pega uma palavra, e com ela um endereço ou caminho inteiro, ou o que está
  entre parênteses ou aspas.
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

## Endereços e caminhos
{: #addresses-and-paths}

Na janela, um caminho ou endereço que leva a algum lugar ganha pontos discretos embaixo quando o ponteiro para sobre
ele. Segure Ctrl para vê-lo sublinhado e clique para abri-lo. Um caminho que um programa quebrou em várias linhas também
abre, se o caminho emendado existir. `file:12:5` abre naquela linha e coluna.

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
