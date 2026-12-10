# ARA 330 — Álgebra Abstrata: grupos.
#
# Grupo cíclico Z/nZ, grupo simétrico S_n (permutações), grupo diedral D_n,
# subgrupos, classes laterais, teorema de Lagrange, centro, comutador e
# homomorfismos (núcleo, imagem, primeiro teorema do isomorfismo).

require "set"

module Ara330
  module Grupo
    # Grupo cíclico aditivo Z/nZ.
    class Ciclico
      getter n : Int32

      def initialize(@n : Int32)
        raise ArgumentError.new("n deve ser >= 1") if @n < 1
      end

      def ordem : Int32
        @n
      end

      def elementos : Array(Int32)
        (0...@n).to_a
      end

      def soma(a : Int32, b : Int32) : Int32
        (a + b) % @n
      end

      # Ordem do elemento a em Z/nZ: n / mdc(n, a).
      def ordem_elemento(a : Int32) : Int32
        a = a % @n
        return 1 if a == 0
        @n // a.gcd(@n)
      end

      def geradores : Array(Int32)
        (0...@n).select { |a| a.gcd(@n) == 1 }
      end

      def gerador?(a : Int32) : Bool
        a.gcd(@n) == 1
      end

      # Subgrupo gerado por a: {0, a, 2a, ...} mod n.
      def subgrupo_gerado(a : Int32) : Array(Int32)
        ord = ordem_elemento(a)
        (0...ord).map { |k| (k * a) % @n }.sort
      end
    end

    # Permutação de {0, ..., n-1} dada pela imagem de cada elemento.
    struct Permutacao
      getter n : Int32
      getter imagem : Array(Int32)

      def initialize(@n : Int32, @imagem : Array(Int32))
      end

      def self.identidade(n : Int32) : Permutacao
        new(n, (0...n).to_a)
      end

      def self.transposicao(n : Int32, i : Int32, j : Int32) : Permutacao
        img = (0...n).to_a
        img[i], img[j] = img[j], img[i]
        new(n, img)
      end

      # Ciclo (c0 c1 c2 ...) com índices 0-based: c0 -> c1 -> c2 -> ... -> c0.
      def self.ciclo(n : Int32, ciclo : Array(Int32)) : Permutacao
        img = (0...n).to_a
        ciclo.each_with_index do |v, idx|
          img[v] = ciclo[(idx + 1) % ciclo.size]
        end
        new(n, img)
      end

      # Composição self ∘ outra: aplica outra primeiro, depois self.
      def compor(outra : Permutacao) : Permutacao
        Permutacao.new(@n, (0...@n).map { |i| @imagem[outra.imagem[i]] })
      end

      def inversa : Permutacao
        img = Array(Int32).new(@n, 0)
        (0...@n).each { |i| img[@imagem[i]] = i }
        Permutacao.new(@n, img)
      end

      # Ciclos disjuntos de tamanho > 1 (índices 0-based).
      def ciclos : Array(Array(Int32))
        visitado = Array(Bool).new(@n, false)
        resultado = [] of Array(Int32)
        (0...@n).each do |i|
          next if visitado[i]
          ciclo = [] of Int32
          j = i
          until visitado[j]
            visitado[j] = true
            ciclo << j
            j = @imagem[j]
          end
          resultado << ciclo if ciclo.size > 1
        end
        resultado
      end

      # Ordem = mmc dos comprimentos dos ciclos.
      def ordem : Int32
        ciclos.reduce(1) { |acc, c| acc.lcm(c.size) }
      end

      # Sinal: +1 se par, -1 se ímpar.
      def sinal : Int32
        total_ciclos = ciclos.size + (@n - ciclos.sum(&.size))
        ((@n - total_ciclos).even?) ? 1 : -1
      end

      def identidade? : Bool
        @imagem == (0...@n).to_a
      end

      # Notação de ciclos com índices 1-based, ex.: "(132)"; "e" para a identidade.
      def to_s_ciclos : String
        cs = ciclos
        return "e" if cs.empty?
        cs.map { |c| "(" + c.map { |x| (x + 1).to_s }.join("") + ")" }.join("")
      end
    end

    # Todas as permutações de {0, ..., n-1}, em ordem lexicográfica.
    def self.permutacoes(n : Int32) : Array(Permutacao)
      resultado = [] of Permutacao
      gerar_permutacoes((0...n).to_a, 0, resultado, n)
      resultado
    end

    private def self.gerar_permutacoes(arr : Array(Int32), inicio : Int32, resultado : Array(Permutacao), n : Int32)
      if inicio == arr.size
        resultado << Permutacao.new(n, arr.dup)
      else
        (inicio...arr.size).each do |i|
          arr[inicio], arr[i] = arr[i], arr[inicio]
          gerar_permutacoes(arr, inicio + 1, resultado, n)
          arr[inicio], arr[i] = arr[i], arr[inicio]
        end
      end
    end

    # Grupo simétrico S_n.
    class Simetrico
      getter n : Int32

      def initialize(@n : Int32)
        raise ArgumentError.new("n deve ser >= 1") if @n < 1
      end

      def ordem : Int32
        (1..@n).reduce(1) { |acc, k| acc * k }
      end

      def elementos : Array(Permutacao)
        Grupo.permutacoes(@n)
      end

      # Centro: permutações que comutam com todas. Trivial para n >= 3.
      def centro : Array(Permutacao)
        els = elementos
        els.select { |g| els.all? { |h| g.compor(h) == h.compor(g) } }
      end

      # Subgrupo alternado A_n: permutações pares.
      def alternado : Array(Permutacao)
        elementos.select { |p| p.sinal == 1 }
      end

      # Comutador [a, b] = a·b·a⁻¹·b⁻¹.
      def comutador(a : Permutacao, b : Permutacao) : Permutacao
        a.compor(b).compor(a.inversa).compor(b.inversa)
      end
    end

    # Elemento do grupo diedral D_n: r^k (reflexao = false) ou s·r^k.
    struct DiedralElemento
      getter reflexao : Bool
      getter k : Int32

      def initialize(@reflexao : Bool, @k : Int32)
      end

      def to_s : String
        reflexao ? "s·r^#{k}" : "r^#{k}"
      end
    end

    # Grupo diedral D_n: simetrias do polígono regular de n lados.
    # Relações: r^n = e, s² = e, s·r·s = r⁻¹.
    class Diedral
      getter n : Int32

      def initialize(@n : Int32)
        raise ArgumentError.new("n deve ser >= 3") if @n < 3
      end

      def ordem : Int32
        2 * @n
      end

      def rotacao(k : Int32) : DiedralElemento
        DiedralElemento.new(false, k % @n)
      end

      def reflexao(k : Int32) : DiedralElemento
        DiedralElemento.new(true, k % @n)
      end

      def multiplicar(a : DiedralElemento, b : DiedralElemento) : DiedralElemento
        if !a.reflexao && !b.reflexao
          rotacao(a.k + b.k)
        elsif !a.reflexao && b.reflexao
          reflexao(b.k - a.k)
        elsif a.reflexao && !b.reflexao
          reflexao(a.k + b.k)
        else
          rotacao(b.k - a.k)
        end
      end

      def elementos : Array(DiedralElemento)
        (0...@n).map { |k| rotacao(k) } + (0...@n).map { |k| reflexao(k) }
      end

      # Centro de D_n: {e, r^(n/2)} se n par; {e} se n ímpar.
      def centro : Array(DiedralElemento)
        if @n.even?
          [rotacao(0), rotacao(@n // 2)]
        else
          [rotacao(0)]
        end
      end
    end

    # Fecho do conjunto gerador por composição e inverso (subgrupo gerado).
    def self.fecho_simetrico(n : Int32, geradores : Array(Permutacao)) : Array(Permutacao)
      conjunto = Set(Permutacao){Permutacao.identidade(n)}
      geradores.each { |g| conjunto << g }
      mudou = true
      while mudou
        mudou = false
        atual = conjunto.to_a
        atual.each do |g|
          atual.each do |h|
            prod = g.compor(h)
            unless conjunto.includes?(prod)
              conjunto << prod
              mudou = true
            end
          end
          inv = g.inversa
          unless conjunto.includes?(inv)
            conjunto << inv
            mudou = true
          end
        end
      end
      conjunto.to_a.sort_by(&.to_s_ciclos)
    end

    # Classes laterais à esquerda de um subgrupo (listas de elementos).
    def self.classes_laterais(elementos : Array(Permutacao), subgrupo : Array(Permutacao)) : Array(Array(Permutacao))
      restantes = Set(Permutacao).new(elementos)
      classes = [] of Array(Permutacao)
      until restantes.empty?
        g = restantes.first
        classe = subgrupo.map { |h| g.compor(h) }.sort_by(&.to_s_ciclos)
        classes << classe
        classe.each { |x| restantes.delete(x) }
      end
      classes
    end

    # Teorema de Lagrange: a ordem do subgrupo divide a ordem do grupo.
    def self.lagrange_vale?(ordem_grupo : Int32, ordem_subgrupo : Int32) : Bool
      ordem_grupo % ordem_subgrupo == 0
    end

    # Homomorfismo sinal: S_n -> {+1, -1}.
    # Núcleo = A_n (permutações pares); imagem = {+1, -1} (n >= 2).
    # Primeiro teorema do isomorfismo: S_n / A_n ≅ C_2.
    def self.sinal_homomorfismo(n : Int32) : NamedTuple(nucleo: Array(Permutacao), imagem: Array(Int32), quociente: String)
      {
        nucleo:    Simetrico.new(n).alternado,
        imagem:    n >= 2 ? [1, -1] : [1],
        quociente: "S_#{n}/A_#{n} ≅ C_2",
      }
    end

    # Homomorfismo redução mod n: Z -> Z/nZ.
    # Núcleo = nZ (múltiplos de n); imagem = Z/nZ; Z/nZ ≅ Z/nZ.
    def self.reducao_homomorfismo(n : Int32) : NamedTuple(nucleo_descricao: String, imagem: Array(Int32), quociente: String)
      {
        nucleo_descricao: "nZ = {..., #{-2 * n}, #{-n}, 0, #{n}, #{2 * n}, ...} (múltiplos de #{n})",
        imagem:           (0...n).to_a,
        quociente:        "Z/#{n}Z ≅ Z/#{n}Z",
      }
    end
  end
end
