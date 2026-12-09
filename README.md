# ARA 330 — Álgebra Abstrata

<p align="center">
  <img src="assets/logo.svg" alt="ARA 330 — Álgebra Abstrata" width="480">
</p>

<p align="center">
  <strong>“A estrutura por trás da simetria.”</strong>
</p>

<p align="center">
  Agente de álgebra abstrata em <strong>Crystal 1.22.3</strong>, só a stdlib, zero dependências externas.
</p>

<p align="center">
  por <strong>allyxzs</strong>
</p>

---

## O que é

O ARA 330 é um agente especializado em **álgebra abstrata**: ele trabalha com
grupos, anéis, corpos finitos e polinômios, sempre com valores exatos e
verificáveis à mão. Nada aqui é "mágica de biblioteca": cada estrutura é
construída do zero — permutações, aritmética modular, polinômios sobre corpos
finitos e o algoritmo de Euclides.

## Demonstração

![Demo do ARA 330](assets/demo.gif)

![Print do ARA 330](assets/print.png)

```
ARA 330 — Álgebra Abstrata
A estrutura por trás da simetria.

== Grupos ==
Z/6Z (cíclico, ordem 6): geradores 1, 5; ordem de 2 é 3; ordem de 3 é 2
S_3 (simétrico, ordem 6): (12)(13) = (132); sinal de (132) é +1; centro {e}
D_4 (diedral, ordem 8): r^4 = e; s² = e; srs = r^3
Lagrange: |A_3| = 3 divide |S_3| = 6; classes laterais de A_3 em S_3: 2

== Anéis ==
Z/12Z: unidades 1, 5, 7, 11; inverso de 5 é 5 (5·5 = 25 ≡ 1 mod 12)
Z/7Z é corpo (7 é primo); inverso de 3 é 5 (3·5 = 15 ≡ 1 mod 7)

== Corpos finitos ==
GF(2^3) com x^3 + x + 1: 8 elementos
x · x² = x + 1; inverso de x é x^2 + 1
GF(2^3)* é cíclico de ordem 7 (gerado por x, ordem de x é 7)

== Polinômios sobre GF(2) ==
x^3 + x + 1 é irredutível; derivada de x^3 + x + 1 é x^2 + 1
mdc(x^2 + 1, x + 1) = x + 1

== Homomorfismos ==
sinal: S_3 → {±1}; núcleo = A_3 (|A_3| = 3); imagem = {+1, -1}; S_3/A_3 ≅ C_2
```

## Instalação

Pré-requisitos: **Crystal 1.22.3** (tarball oficial em
[crystal-lang/crystal](https://github.com/crystal-lang/crystal/releases)).

Baixe o tarball `crystal-1.22.3-1-linux-x86_64.tar.gz`, extraia na sua
pasta pessoal e coloque o Crystal no PATH:

```sh
tar -xzf crystal-1.22.3-1-linux-x86_64.tar.gz -C "$HOME"
export PATH="$HOME/crystal-1.22.3-1/bin:$PATH"
```

```sh
git clone https://github.com/allyxzs/ara330.git
cd ara330
make build
./ara330-bin --version   # ARA 330 1.0.0
```

Ou use o lançador, que compila sozinho quando necessário:

```sh
bin/ara330 demo
```

## Uso (CLI)

```sh
ara330 demo                    # demonstração com os exemplos canônicos
ara330 --version               # ARA 330 1.0.0
ara330 grupo ciclico 6         # Z/6Z: ordem, geradores, ordens
ara330 grupo simetrico 3       # S_3: elementos, centro, alternado
ara330 grupo diedral 4         # D_4: elementos, centro, relações
ara330 anel 12                 # Z/12Z: unidades, inversos, é corpo?
ara330 corpo 2 3               # GF(2^3) com x^3 + x + 1
ara330 corpo 7                 # GF(7), corpo primo
ara330 polinomio               # x^3 + x + 1 sobre GF(2)
ara330 polinomio 2 1,1,0,1 1,1 # polinômio e mdc com x + 1
ara330 tabela-svg > tabela.svg # tabela de GF(2^3) em SVG
ara330 serve                   # servidor web na porta 3300
ara330 serve --port 3300
```

Uso inválido sai com código 2 e mensagem em português.

## Matemática, passo a passo

### Grupos

- **Cíclico Z/nZ.** A ordem de `a` é `n / mdc(n, a)`. Em Z/6Z, os geradores
  são 1 e 5; a ordem de 2 é 3 (2+2+2 = 6 ≡ 0) e a de 3 é 2.
- **Simétrico S_n.** Permutações com composição, inverso, ordem (mmc dos
  comprimentos dos ciclos) e sinal. S_3 tem ordem 6. Exemplo clássico:
  (12)(13) = (132) — aplique (13) primeiro: 1→3, depois (12): 3→3, logo
  1→3; 3→1→2, logo 3→2; 2→2→1, logo 2→1. O ciclo é (1 3 2).
- **Diedral D_n.** Simetrias do polígono regular: `r^n = e`, `s² = e`,
  `s·r·s = r⁻¹`. D_4 tem ordem 8 e centro {e, r²}.
- **Lagrange.** A ordem de um subgrupo divide a ordem do grupo: |A_3| = 3
  divide |S_3| = 6, e A_3 tem 2 classes laterais em S_3.
- **Centro e comutador.** O centro de S_3 é trivial ({e}); o comutador de
  (12) e (13) é (123), um 3-ciclo.

### Anéis

- **Z/nZ.** Soma e produto mod n, unidades (mdc com n igual a 1) e inversos
  pelo algoritmo de Euclides estendido. Em Z/12Z as unidades são 1, 5, 7, 11
  e o inverso de 5 é 5, pois 5·5 = 25 ≡ 1 (mod 12).
- **Z/nZ é corpo se e somente se n é primo.** Z/7Z é corpo; o inverso de 3
  é 5, pois 3·5 = 15 ≡ 1 (mod 7).
- **Ideais e quociente.** O ideal (3) de Z é o conjunto dos múltiplos de 3;
  o quociente Z/(n) é isomorfo a Z/nZ.

### Corpos finitos

- **GF(p).** Corpo primo: aritmética mod p com inversos.
- **GF(p^n).** Quociente GF(p)[x]/(polinômio irredutível). O exemplo canônico
  é GF(2^3) com x³+x+1, que tem 8 elementos. Nele:
  - x · x² = x³ = x + 1 (pois x³+x+1 = 0);
  - o inverso de x é x²+1, pois x·(x²+1) = x³+x = (x+1)+x = 1;
  - o grupo multiplicativo GF(2^3)* é cíclico de ordem 7, gerado por x.

![Tabela de multiplicação de GF(2^3)](assets/tabela.svg)

### Polinômios sobre GF(p)

Soma, produto, divisão com resto, mdc (Euclides), derivada formal, avaliação
e teste de irredutibilidade por tentativa de fatores mônicos. Exemplos sobre
GF(2):

- x³+x+1 é irredutível (não tem raiz: f(0) = 1, f(1) = 1);
- a derivada de x³+x+1 é x²+1 (pois 3 ≡ 1 mod 2);
- mdc(x²+1, x+1) = x+1, pois x²+1 = (x+1)² em característica 2.

### Homomorfismos

- **Sinal** `S_3 → {±1}`: núcleo = A_3 (ordem 3), imagem = {+1, −1}.
  Primeiro teorema do isomorfismo: **S_3/A_3 ≅ C_2**.
- **Redução mod n** `Z → Z/nZ`: núcleo = nZ (múltiplos de n), imagem = Z/nZ.

## Servidor web

```sh
ara330 serve --port 3300
```

Abra <http://127.0.0.1:3300> no navegador.

| Rota | Descrição |
| --- | --- |
| `/` | Página inicial com a demonstração e links da API |
| `/api/grupo?tipo=ciclico&n=6` | Grupo cíclico Z/6Z em JSON |
| `/api/grupo?tipo=simetrico&n=3` | Grupo simétrico S_3 em JSON |
| `/api/grupo?tipo=diedral&n=4` | Grupo diedral D_4 em JSON |
| `/api/corpo?p=2&n=3` | Corpo GF(2^3) em JSON (com tabela) |
| `/api/corpo?p=7` | Corpo primo GF(7) em JSON |
| `/api/polinomio?p=2&a=1,1,0,1` | Polinômio x³+x+1 em JSON |
| `/api/polinomio?p=2&a=1,0,1&b=1,1` | Polinômio com mdc |
| `/api/tabela.svg` | Tabela de multiplicação de GF(2^3) em SVG |

Contrato da API: **400** quando falta parâmetro, **404** para rota
desconhecida e **405** para método diferente de GET. Coeficientes de
polinômios são informados do menor para o maior grau, separados por vírgula
(ex.: `1,1,0,1` = x³+x+1).

Exemplo:

```sh
$ curl -s "http://127.0.0.1:3300/api/grupo?tipo=simetrico&n=3"
{"tipo":"simetrico","n":3,"ordem":6,"elementos":["e","(23)","(12)","(123)","(13)","(132)"],"centro":["e"],"alternado":["e","(123)","(132)"]}
```

## Testes

```sh
make test   # crystal spec — 106 testes
make build  # compila o binário ara330-bin
make demo   # roda a demonstração
```

Os testes cobrem grupos (cíclico, simétrico, diedral, Lagrange, centro,
comutador, homomorfismos), anéis (Z/nZ, unidades, inversos, ideais),
corpos finitos (GF(p), GF(2^3), tabela de multiplicação), polinômios
(irredutibilidade, mdc, derivada), CLI e API JSON.

## Estrutura do projeto

```
ara330/
├── shard.yml                 # manifesto (Crystal 1.22.3, sem dependências)
├── src/
│   ├── main.cr               # ponto de entrada
│   └── ara330/
│       ├── grupo.cr          # cíclico, simétrico, diedral, homomorfismos
│       ├── anel.cr           # Z/nZ, unidades, ideais, quociente
│       ├── corpo.cr          # GF(p), GF(p^n), tabela em SVG
│       ├── polinomio.cr      # polinômios sobre GF(p)
│       └── cli.cr            # CLI, demo e servidor web
├── spec/                     # 106 testes (crystal spec)
├── bin/ara330                # lançador executável
├── tools/make_gifs.py        # gera demo.gif e print.png
├── assets/                   # logo.svg, tabela.svg, demo.gif, print.png
├── Makefile
└── .github/workflows/ci.yml  # CI: build + testes + demo + --version
```

## Licença

MIT — veja [LICENSE](LICENSE).
