# GitHub
{: #github}

*Painel lateral: GitHub*, ou Ctrl-B `G`, lista as issues e os pull requests do repositório sem um navegador.

![A página GitHub com uma lista de issues abertas e suas etiquetas.](../assets/manual/github-light.webp "As issues do repositório, primeiro as de atividade mais recente.")

Não usa o GitHub? Desligue-o em [Módulos](settings.md#modules) nas configurações, e a página some.

## Orientar-se
{: #find-your-way}

Issues e pull requests do repositório, primeiro os de atividade mais recente, 50 por vez com *Carregar mais*.

- `i` e `p` alternam entre eles, `o` entre abertos e fechados, `f` ou o sinal à direita mostra os filtros, `l` mostra só uma etiqueta, `u` escolhe o remoto (um fork
  começa com `upstream`), `d` mostra o diff inteiro de um pull request, `b` abre a linha no navegador e `r` lê de novo.
- `/` ou o campo no topo busca neles: nos títulos e, com *Buscar em*, também nos textos e comentários.
- O botão direito, ou `m`, mostra o que dá para fazer com uma linha: abrir no navegador, copiar o link, comentar ou
  enviar a um agente.

## Ler um item
{: #read-one}

Enter abre uma linha como página, com os comentários; `n` vai ao próximo, e comentar, agente e mais ficam no canto
superior direito. Um pull request então lista os arquivos dele embaixo, e Enter em um abre o patch.

![A página de uma issue, com a descrição e dois comentários.](../assets/manual/issue-light.webp "A página de uma issue. Comentar, agente e mais ficam no canto superior direito.")

Pull requests que dependem uns dos outros ficam juntos, ligados por uma linha, e o da branch em checkout aqui também
fica no topo.

Abaixo de cada um aberto está a situação dele: `✓5` verificações passaram, `✗1/5` falharam, `●3/5` passaram e o resto
ainda está em andamento, se está aprovado ou se pedem mudanças, e conflitos.

Isso é lido a cada 20 segundos e exige um login. A página tem todas as verificações, quem o revisou e se é possível
fazer o merge.

## Comentar, ou passar para um agente
{: #comment-or-give-it-to-an-agent}

`c` escreve um comentário, o que exige um login com permissão; Ctrl-S envia, e um comentário fechado sem enviar fica
guardado enquanto o ttb está aberto.

`a` envia ao agente em primeiro plano, ou deixa escolher um; você vê a mensagem antes de ela sair. Num pull request o
agente também pode fazer o checkout, e `w` começa o trabalho numa issue em uma worktree própria.

O agente precisa rodar em um painel do espaço de trabalho. Se aparecer *no agent runs in this workspace*, inicie um
antes, ou pressione `w`.

## Entrar na conta
{: #sign-in}

O login é `GH_TOKEN`, `GITHUB_TOKEN` ou o do GitHub CLI; repositórios públicos funcionam sem login, com 60 pedidos por
hora. O ttb pergunta a partir do seu computador, também para um espaço de trabalho remoto, e só enquanto a página está
aberta.

O jeito mais simples é a [CLI do GitHub](https://cli.github.com). Rode isto uma vez em um shell:

```sh
gh auth login
```

Com várias contas no GitHub CLI, uma que consiga ver o repositório é encontrada e guardada para o dono dele.

## O que ela não faz
{: #what-it-cant-do}

Ele precisa do `curl`. O GitHub Enterprise não é suportado.

O que não pôde ser carregado diz por quê, com *Tentar de novo* embaixo.
