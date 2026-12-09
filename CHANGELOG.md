# Changelog — ARA 330

## 1.0.0 — 2026-12-09

- Primeiro lançamento: agente de álgebra abstrata em Crystal 1.22.3, só a stdlib.
- Grupos: cíclico Z/nZ, simétrico S_n, diedral D_n, subgrupos, classes laterais,
  Lagrange, centro, comutador e homomorfismos (núcleo, imagem, isomorfismo).
- Anéis: aritmética em Z/nZ, unidades e inversos, ideais e anel quociente.
- Corpos finitos: GF(p) e GF(p^n) com polinômio irredutível (ex.: GF(2^3)).
- Polinômios sobre GF(p): soma, produto, divisão, mdc, derivada, irredutibilidade.
- CLI em português (`demo`, `grupo`, `anel`, `corpo`, `polinomio`, `serve`).
- Servidor web na porta 3300 com API JSON e tabela de GF(2^3) em SVG.
- 106 testes com `crystal spec`, todos passando.
