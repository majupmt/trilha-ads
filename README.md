# Trilha ADS 🏝️

Um jogo de estudo para o curso de **Análise e Desenvolvimento de Sistemas**. Cada módulo do curso vira uma ilha no mapa, e cada ilha tem uma trilha de desafios práticos: quiz, CSS e DOM ao vivo, funções com testes automáticos, ligar pares, ordenar etapas e mais. Erros voltam na revisão espaçada, o progresso vira um painel pronto para compartilhar, e todo o conteúdo mora num JSON que pode ser trocado por outro curso.

**[▶ Jogar agora](https://majupmt.github.io/trilha-ads/)**

![Resolvendo um desafio de CSS ao vivo](docs/demo.gif)

## Por que fiz

Eu queria um lugar para praticar o que estudo na faculdade de um jeito ativo, em vez de só reler material. A Trilha ADS transforma a grade do curso em desafios curtos, com feedback na hora, e me mostra o que eu já domino e o que preciso revisar.

## Funcionalidades

### 🗺️ Mapa de ilhas
Cada módulo do curso é uma ilha com bandeira, cor própria e contador de desafios. O barquinho mostra onde você está, e dentro de cada ilha os desafios formam uma trilha que termina no projeto da ilha.

![Mapa de ilhas e trilha de desafios](docs/mapa.png)

### 🧩 10 formatos de desafio
São 102 desafios em 10 formatos, cada um valendo um tanto de XP:

| Formato | O que você faz | XP |
|---|---|---|
| Quiz | Escolhe a resposta certa, com explicação depois | 10 |
| Complete o código | Preenche a lacuna num trecho de código | 10 |
| Ligue os pares | Conecta conceitos às definições | 15 |
| Separe nas caixas | Classifica itens em duas categorias | 15 |
| Ponha em ordem | Ordena etapas de um processo | 15 |
| Caça aos erros | Clica nos problemas de uma tela | 20 |
| Relâmpago | Verdadeiro ou falso contra o relógio | 20 |
| CSS ao vivo | Escreve CSS e vê o resultado mudar enquanto digita | 25 |
| DOM ao vivo | Escreve JavaScript que mexe numa página de verdade | 25 |
| Código com testes | Escreve uma função e roda uma bateria de testes | 25 |

Os desafios de código são verificados no próprio navegador. Tem dicas em dois níveis, opção de ver a solução comentada (vale metade do XP) e um **Baú surpresa** que sorteia um desafio valendo XP em dobro.

![Desafio de CSS ao vivo](docs/desafio-css.png)

### 🔁 Revisão espaçada
Errou um desafio ou precisou ver a solução? Ele entra numa fila de revisão e volta em 1, 3 e 7 dias. Acertando de primeira em cada volta, ele sai da fila. O menu mostra quantos itens estão para revisar hoje.

### 📊 Painel de progresso
XP, nível, sequência de dias seguidos, um mapa de calor das últimas 18 semanas e o domínio de cada módulo. O cartão foi pensado para virar print, e tem um botão que copia um texto pronto para postar no LinkedIn.

![Painel de progresso](docs/progresso.png)

### 📚 Módulos (teoria)
Uma aba com 23 tópicos de backend, nuvem, DevOps e arquitetura, cada um com explicação, diagrama, código, caso real, armadilhas comuns e uma pergunta de entrevista. Cada tópico aponta para os desafios da trilha que praticam aquele assunto.

![Aba de módulos](docs/modulos.png)

### 🔨 Construir comigo
Nos desafios de código, o botão **Construir comigo** monta a solução linha a linha na sua frente, explica cada passo e às vezes para e pergunta qual é o próximo, para você pensar junto em vez de só copiar.

### 💡 Lição ao errar
Errou? Além da explicação, aparece uma lição curta do conceito por trás da questão, escolhida pelo assunto do desafio. As lições de cada ilha também ficam reunidas numa aba própria.

### 🧭 Aprofundar a ilha e carreira por fase
Cada ilha tem um painel **Aprofundar** com abas: visão geral, lições, e o que importa naquele módulo para quem está no estágio ou é júnior, pleno ou sênior (o que saber, como provar que sabe, armadilhas, uma pergunta de entrevista e o sinal de que você chegou lá). Na aba de teoria, **Carreira por fase** resume o que se espera em cada etapa e liga cada fase aos tópicos e às ilhas.

### 🙋 Perfil e avatares
Nome, fase atual (estágio, júnior, pleno ou sênior), meta, foco e um avatar ilustrado escolhido entre vários estilos. Na primeira visita, uma tela de boas-vindas pede esses dados e deixa escolher o curso. A fase do perfil marca o "você está aqui" nos painéis de carreira.

### 🤖 IA: correção e assistente
Nos desafios e nos tópicos há um campo "Explique com suas palavras": a IA devolve nota, o que está certo e o que falta. Há também um **Assistente** lateral que sabe em qual desafio você está e se errou, e responde sobre o conteúdo aberto na tela. No app instalado no Mac ele pode usar a IA da Apple, rodando no próprio computador.

Essas partes dependem do ambiente de artifacts do Claude ou do app para Mac. Na versão do GitHub Pages elas ficam escondidas e o resto funciona normalmente.

### 🔌 Curso em JSON plugável
Todo o conteúdo (módulos, desafios, tópicos, níveis e projetos) está em [`curso.json`](curso.json), no formato `trilha-curso/1`. No menu, **Importar outro curso (JSON)** carrega outro arquivo no mesmo formato, com progresso salvo separado. Dá para montar uma trilha de qualquer curso sem mexer no código.

### 📱 Funciona no celular
O layout se adapta a telas pequenas, com menu lateral recolhível e o mapa reorganizado na vertical.

<img src="docs/mobile.png" alt="Versão no celular" width="300">

### 📲 App de iPhone
Em [`ios/`](ios/) tem um app de iPhone em SwiftUI que abre a mesma trilha num `WKWebView` e acrescenta duas coisas que o navegador não dá: o assistente roda com a **IA da Apple no próprio iPhone** (framework FoundationModels, iOS 26 e iPhone com Apple Intelligence) e o **progresso sincroniza com o app do Mac** por uma pasta do iCloud Drive, sem servidor e sem conta paga da Apple. Veja [App de iPhone](#app-de-iphone).

## Usar a Trilha

Dá para jogar direto no site, sem instalar nada, ou clonar o repositório e abrir no seu computador (veja [Como rodar](#como-rodar)).

### Primeira visita
Quem abre a Trilha pela primeira vez vê uma tela de boas-vindas: escolhe nome, avatar, fase (estágio, júnior, pleno ou sênior) e uma meta opcional, e decide entre praticar o curso de ADS que vem pronto ou importar o próprio curso em JSON. Dá para pular e preencher depois em **Meu perfil**.

### Onde ficam seus dados
Tudo fica no `localStorage` do seu navegador: perfil, XP, revisão e progresso de cada curso, separados. Não tem conta nem servidor, e nada é enviado para lugar nenhum. Por isso o progresso não passa sozinho de um aparelho para outro, e some se você limpar os dados do site no navegador.

### O que funciona em cada lugar

| | Site ou `index.html` clonado | Dentro do Claude (artifact) | App instalado no Mac | App de iPhone |
|---|---|---|---|---|
| Mapa, desafios, revisão, progresso, perfil | ✅ | ✅ | ✅ | ✅ |
| Importar outro curso (JSON) | ✅ | ✅ | ✅ | ✅ |
| Correção com IA ("Explique com suas palavras") | escondida | ✅ com o Claude | ✅ com o Claude | escondida |
| Assistente lateral | escondido | ✅ com o Claude | ✅ com a IA da Apple ou o Claude | ✅ com a IA da Apple |
| Progresso sincronizado pelo iCloud Drive | — | — | ✅ | ✅ |

A IA precisa do ambiente de artifacts do Claude, que não existe numa página comum. Fora dele, essas partes somem e o resto funciona igual.

### Monte o seu curso
1. Comece pelo [`exemplos/curso-minimo.json`](exemplos/curso-minimo.json): dois módulos com desafios em formatos diferentes, lições, tópicos de teoria e fases de carreira. Para ver todos os formatos e campos, use o [`curso.json`](curso.json) completo e a seção [Formato do curso](#formato-do-curso).
2. Troque `id`, `titulo` e `curso`. O `id` separa o progresso desse curso dos outros.
3. O que vai além dos desafios é opcional e só aparece se estiver no arquivo:
   - **Lições** (`licoes` dentro de cada módulo): explicações curtas que aparecem sozinhas quando você erra um desafio parecido, e na aba Lições do Aprofundar.
   - **Teoria** (`topicos`): a aba Módulos, com tópicos agrupados por `lv`.
   - **Fases de carreira** (`fases`): as abas Estágio, Júnior, Pleno e Sênior de cada ilha e a "Carreira por fase". Sem esse campo, elas não aparecem.

   Um curso importado nunca mostra o conteúdo da Trilha ADS: só o que vem no próprio JSON.
4. Na Trilha, use **Importar outro curso (JSON)** no menu, ou **Importar meu curso** na tela de boas-vindas. Se algo estiver errado no arquivo, a Trilha diz qual campo falta.

Para gerar um curso com ajuda de uma IA, mande para ela a ementa do seu curso, o arquivo de exemplo e um pedido como este:

```text
Monte um arquivo JSON no formato trilha-curso/1, igual ao exemplo anexo, para o curso abaixo.
Cada disciplina vira um módulo com id curto (M1, M2...), nome, resumo de uma frase e cor.
Crie de 6 a 10 desafios por módulo, misturando os tipos quiz, rel, pares, order, sep e fn
(use fn só se o curso tiver programação), com explicação ("w") e duas dicas ("d") em cada um.
Em cada módulo, inclua de 2 a 4 lições em "licoes" (id, t, kw com palavras-chave, txt, ex, erro).
Inclua de 4 a 8 tópicos de teoria em "topicos" (lv, t, d, why, real, traps, tips, iv, rel com
ids de desafios).
Inclua "fases" no formato trilha-fases/1: em "carreira", as fases estagio, junior, pleno e senior
da área do curso (n, resumo, espera, tecnico, humano, sinais, armadilhas); em "modulos", para
cada id de módulo, um "visao" e as fases estagio, junior, pleno e senior com foco, saber
(pares [título, explicação]), pratica, traps, iv ([pergunta, resposta]) e sinal.
Responda só com o JSON válido.

Ementa:
(cole aqui)
```

> **Cuidado ao importar arquivos de outras pessoas.** Desafios de código (`css`, `js`, `fn`) rodam no seu navegador o verificador que vem dentro do JSON. Importe só cursos que você mesmo montou ou de quem você confia.

## Como rodar

Não tem build nem dependência: é um único arquivo HTML com CSS e JavaScript puros.

```bash
git clone https://github.com/majupmt/trilha-ads.git
cd trilha-ads
```

Depois é só abrir o `index.html` no navegador. Se preferir um servidor local:

```bash
npx serve .
# ou
python3 -m http.server 8000
```

O progresso fica salvo no `localStorage` do navegador.

## App de iPhone

O app é um projeto Xcode pequeno, sem dependências, em [`ios/`](ios/):

- `TrilhaADSApp.swift`: telas (a trilha em tela cheia e os Ajustes nativos).
- `Navegador.swift`: o `WKWebView` e a ponte `window.trilhaNativo` que a página usa para a IA e para avisar o que mudou.
- `PastaSync.swift`: a pasta do iCloud Drive (escolhida uma vez, guardada como bookmark) e a gravação coordenada do `progresso.json`.
- `IAApple.swift`: a IA da Apple pelo `FoundationModels`, com aviso claro quando o aparelho não tem.

Para instalar no seu iPhone com uma conta Apple grátis (o app vale 7 dias; rodar de novo renova sem perder o progresso):

```bash
ios/instalar-iphone.sh        # precisa do Xcode com sua conta e do iPhone pareado
```

Na primeira vez, confie no certificado em Ajustes › Geral › VPN e Gerenciamento de Dispositivos. Para só conferir se compila, use `ios/compilar-simulador.sh`.

**Sincronização.** O app do Mac grava o progresso em `iCloud Drive/Trilha ADS/progresso.json`; no iPhone, escolha essa pasta em **Assistente › ⚙ › Sincronizar com o Mac**. Cada chave do `localStorage` guarda quando mudou, e os dois lados juntam chave por chave, então uma gravação atrasada do iCloud não apaga o que o outro aparelho fez. Se a pasta tiver um `trilha-ads.html`, o iPhone abre essa versão no lugar da que vem no app, o que permite atualizar a trilha sem reinstalar.

## Atualizando a versão do site

O `index.html` e o `curso.json` deste repositório são gerados a partir do app completo pelo script [`ferramentas/publicar.py`](ferramentas/publicar.py), que aplica os ajustes da versão pública, esconde o que só funciona dentro do Claude e confere a saída antes de gravar:

```bash
python3 ferramentas/publicar.py caminho/do/app.html ajustes.json
```

## Formato do curso

Um resumo dos campos principais do `curso.json`:

```jsonc
{
  "formato": "trilha-curso/1",
  "id": "meu-curso",              // separa o progresso de cada curso
  "titulo": "Minha Trilha",
  "curso": "Nome do curso",
  "niveis": ["Iniciante", "..."], // um nome por nível de XP
  "modulos": [
    { "id": "1A", "n": "Nome do módulo", "sh": "Nome curto",
      "d": "Disciplinas", "c": "#ff7a45", "t": "#fff",
      "resumo": "...", "projeto": { "titulo": "...", "req": ["..."] } }
  ],
  "desafios": [
    { "id": "1A-0", "m": "1A", "t": "quiz", "h": "Título",
      "q": "Pergunta", "o": ["A", "B", "C"], "a": 1,
      "w": "Explicação", "d": ["Dica 1", "Dica 2"] }
  ],
  "topicos": [ { "lv": "Grupo", "t": "Título", "d": "Resumo", "code": "...", "tips": ["..."], "rel": ["1A-0"] } ],
  "fases": {                      // opcional
    "formato": "trilha-fases/1",
    "carreira": [ { "id": "estagio", "n": "Estágio → Júnior", "resumo": "...", "espera": ["..."], "niveis": ["Grupo"] } ],
    "modulos": { "1A": { "visao": "...", "estagio": { "foco": "...", "saber": [["Título", "Explicação"]], "pratica": "...", "traps": ["..."], "iv": ["Pergunta", "Resposta"], "sinal": "..." } } }
  }
}
```

Num módulo, `licoes` é uma lista de `{ "id", "t", "kw", "txt", "ex", "erro" }`: `kw` são palavras-chave separadas por vírgula, usadas para achar a lição certa quando você erra. Em `fases`, as chaves de fase são `estagio`, `junior`, `pleno` e `senior`, todas opcionais, e `niveis` liga uma fase aos grupos (`lv`) de tópicos.

O campo `t` de cada desafio define o formato (`quiz`, `lac`, `pares`, `sep`, `order`, `hunt`, `rel`, `css`, `js` ou `fn`), e cada formato tem seus próprios campos. O arquivo deste repositório serve de exemplo completo de todos eles.

## Tecnologias

- HTML, CSS e JavaScript puros, sem framework e sem build
- SVG desenhado no código para o mapa e as trilhas
- `localStorage` para salvar o progresso
- Verificação dos desafios de código dentro do navegador
- Feito em parceria com o Claude, da Anthropic

## Licença

[MIT](LICENSE)
