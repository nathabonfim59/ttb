# No prompt
{: #at-the-prompt}

O ttb ajuda com a linha que você digita no shell. Ele acrescenta isso ao shell quando o inicia, e a sua própria
configuração fica como está.

## Editar a linha
{: #edit-the-line}

Um clique põe o cursor na linha que você digita. Selecione parte da linha e digite para substituí-la, apague-a com
Backspace ou recorte-a com Ctrl-X. Ctrl-Z desfaz a última mudança. Isso funciona no bash, no zsh e no fish, onde é
também o ttb que sugere o resto da linha, no lugar do fish. Se um prompt ocupa a maior parte da linha, o que você digita
começa na seguinte.

Shift-Enter ou Alt-Enter começa outra linha em vez de executar a primeira (Alt-Enter em um terminal), e Enter executa
todas.

## Sugestões
{: #suggestions}

No bash, no zsh e no PowerShell, uma sugestão em cinza, tirada do seu histórico, segue o que você digita: a seta para a
direita a aceita.

Com algo digitado, a seta para cima ou Ctrl-P percorre os comandos que começam igual, e a seta para baixo volta ao que
você digitou. Em uma linha vazia, elas fazem o que o seu shell faz.

![Um shell onde git s foi digitado e o resto, tatus -s, aparece em cinza logo depois.](../assets/manual/suggest-light.webp "“git s” foi digitado, o resto é uma sugestão. A seta para a direita a aceita.")

Os comandos que você rodou nesta pasta vêm primeiro, e os que falharam ficam de fora.

## Conclusão
{: #completion}

Tab abre um menu de conclusões com descrições sob a palavra, e Ctrl-R busca no histórico.

![Uma lista de comandos do git que começam com ch, cada um com uma descrição.](../assets/manual/complete-light.webp "Tab depois de “git ch”.")

No menu, Tab e as setas vão de uma à outra, Enter ou um clique aceita a marcada, e digitar reduz a lista; enquanto
nenhuma está marcada, Enter executa a linha.

Quando há mais do que cabe, *Buscar* na borda de baixo, ou Ctrl-F, abre todas em uma caixa grande que acha qualquer
parte de um nome.

Tab também conhece os valores que muitas opções aceitam e procura nomes onde o shell está: branches, alvos do `make`,
scripts do `npm`, pacotes do `cargo`, contêineres, units e hosts de `ssh`.

## Buscar no histórico
{: #search-the-history}

Ctrl-R mostra quando um comando rodou pela última vez e, com `✗`, como ele falhou. O que você rodou com frequência, há
pouco ou nesta pasta vem primeiro. Enter põe um comando no prompt; Alt-Enter, ou Ctrl-Enter na janela, o executa. O
histórico é o arquivo do próprio shell; quando e como um comando terminou é guardado ao lado dele pelo ttb, que só sabe
disso para comandos rodados no ttb.

![Os comandos do histórico, do mais novo ao mais antigo. O primeiro terminou com 2.](../assets/manual/history-light.webp "Ctrl-R. “make lint” acaba de falhar com o código de saída 2.")

`per_pane_history` nas [configurações](all-settings.md#terminal) dá a cada painel um histórico próprio, que volta para o
compartilhado quando o painel fecha.

## Se não aparecer
{: #if-it-isnt-there}

- *Sugestões e cores no prompt*, *Menu de conclusão com Tab* e *Busca no histórico com Ctrl-R* nas configurações,
  *Terminal*, ligam e desligam cada parte.
- A página Info do painel lateral diz **A integração com o shell não iniciou** quando um arquivo de início do seu shell
  substitui o shell ou o prompt dele. Então o ttb não sabe onde a linha começa. Procure ali um `exec` de outro shell.
- Com `args` na configuração `shell`, o shell começa exatamente como está escrito, sem nada disso.
- Também funciona por `ssh` quando foi o ttb que abriu a conexão: veja [o shell de lá](remote.md#the-shell-there).
