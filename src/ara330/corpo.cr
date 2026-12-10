# ARA 330 — Álgebra Abstrata: corpos finitos.
#
# Corpo primo GF(p) e corpo GF(p^n) construído como quociente
# GF(p)[x]/(polinômio irredutível), com inversos multiplicativos
# (Euclides estendido) e tabela de multiplicação em SVG.

require "./polinomio"
require "./anel"

module Ara330
  module Corpo
    # Corpo primo GF(p): aritmética mod p.
    class GFp
      getter p : Int32

      def initialize(@p : Int32)
        raise ArgumentError.new("p deve ser primo") unless Anel::ZnZ.new(@p).primo?
      end

      def ordem : Int32
        @p
      end

      def soma(a : Int32, b : Int32) : Int32
        (a + b) % @p
      end

      def produto(a : Int32, b : Int32) : Int32
        (a * b) % @p
      end

      def inverso(a : Int32) : Int32
        a = a % @p
        raise ArgumentError.new("0 não tem inverso") if a == 0
        Anel::ZnZ.new(@p).inverso(a).not_nil!
      end

      def divisao(a : Int32, b : Int32) : Int32
        produto(a, inverso(b))
      end

      def potencia(a : Int32, e : Int32) : Int32
        Anel::ZnZ.new(@p).potencia(a, e)
      end
    end

    # Corpo GF(p^n) = GF(p)[x]/(irredutível). Elementos são polinômios
    # de grau < n sobre GF(p).
    class GFpn
      getter p : Int32
      getter n : Int32
      getter irredutivel : Polinomio::Poli

      def initialize(@p : Int32, @n : Int32, @irredutivel : Polinomio::Poli)
        raise ArgumentError.new("grau do polinômio irredutível deve ser n") unless @irredutivel.grau == @n
        raise ArgumentError.new("polinômio deve ser irredutível") unless @irredutivel.irredutivel?
      end

      # GF(2^3) com x^3 + x + 1, o exemplo canônico do projeto.
      def self.gf8 : GFpn
        new(2, 3, Polinomio::Poli.new(2, [1, 1, 0, 1]))
      end

      # GF(p^n) com o primeiro polinômio mônico irredutível de grau n
      # (busca por tentativa, adequada para p e n pequenos).
      def self.com_irredutivel(p : Int32, n : Int32) : GFpn
        total = p ** n
        (0...total).each do |m|
          cs = Array(Int32).new(n, 0)
          resto = m
          (0...n).each do |i|
            cs[i] = resto % p
            resto //= p
          end
          cs << 1
          poli = Polinomio::Poli.new(p, cs)
          return new(p, n, poli) if poli.irredutivel?
        end
        raise ArgumentError.new("nenhum polinômio irredutível de grau #{n} sobre GF(#{p})")
      end

      def ordem : Int32
        @p ** @n
      end

      def elemento(coefs : Array(Int32)) : Polinomio::Poli
        Polinomio::Poli.new(@p, coefs)
      end

      # Elemento a partir do inteiro em base p (dígitos = coeficientes).
      def elemento_de_int(v : Int32) : Polinomio::Poli
        cs = Array(Int32).new(@n, 0)
        resto = v
        (0...@n).each do |i|
          cs[i] = resto % @p
          resto //= @p
        end
        Polinomio::Poli.new(@p, cs)
      end

      def int_de_elemento(a : Polinomio::Poli) : Int32
        valor = 0
        (a.coefs.size - 1).downto(0) { |i| valor = valor * @p + a.coefs[i] }
        valor
      end

      def soma(a : Polinomio::Poli, b : Polinomio::Poli) : Polinomio::Poli
        a + b
      end

      def produto(a : Polinomio::Poli, b : Polinomio::Poli) : Polinomio::Poli
        (a * b).resto(@irredutivel)
      end

      # Inverso multiplicativo (Euclides estendido para polinômios).
      def inverso(a : Polinomio::Poli) : Polinomio::Poli
        raise ArgumentError.new("0 não tem inverso") if a.zero?
        r0, r1 = @irredutivel, a
        s0, s1 = Polinomio::Poli.zero(@p), Polinomio::Poli.um(@p)
        while !r1.zero?
          q, r = r0.divmod(r1)
          r0, r1 = r1, r
          s0, s1 = s1, s0 - q * s1
        end
        s0.resto(@irredutivel)
      end

      def potencia(a : Polinomio::Poli, e : Int32) : Polinomio::Poli
        resultado = Polinomio::Poli.um(@p)
        base = a
        exp = e
        while exp > 0
          resultado = produto(resultado, base) if exp.odd?
          base = produto(base, base)
          exp //= 2
        end
        resultado
      end

      def elementos : Array(Polinomio::Poli)
        (0...ordem).map { |v| elemento_de_int(v) }
      end

      # Tabela de multiplicação: linhas e colunas na ordem dos elementos.
      def tabela : Array(Array(Polinomio::Poli))
        els = elementos
        els.map { |a| els.map { |b| produto(a, b) } }
      end

      # Ordem multiplicativa de a (menor e > 0 com a^e = 1).
      def ordem_multiplicativa(a : Polinomio::Poli) : Int32
        raise ArgumentError.new("0 não tem ordem multiplicativa") if a.zero?
        e = 1
        atual = a
        while atual != Polinomio::Poli.um(@p)
          atual = produto(atual, a)
          e += 1
          raise ArgumentError.new("ordem não encontrada") if e > ordem
        end
        e
      end

      # SVG da tabela de multiplicação (cabeçalho + grade).
      def tabela_svg : String
        els = elementos
        tab = tabela
        rotulos = els.map(&.to_s)
        largura_celula = 74
        altura_celula = 30
        margem = 8
        largura = largura_celula * (els.size + 1) + margem * 2
        altura = altura_celula * (els.size + 1) + margem * 2 + 34
        String.build do |io|
          io << %(<svg xmlns="http://www.w3.org/2000/svg" width="#{largura}" height="#{altura}" viewBox="0 0 #{largura} #{altura}">\n)
          io << %(<rect x="0" y="0" width="#{largura}" height="#{altura}" fill="#ffffff"/>\n)
          io << %(<text x="#{largura // 2}" y="24" text-anchor="middle" font-family="sans-serif" font-size="16" font-weight="bold" fill="#222222">Tabela de multiplicação — GF(#{@p}^#{@n})</text>\n)
          io << %(<text x="#{largura // 2}" y="44" text-anchor="middle" font-family="sans-serif" font-size="12" fill="#555555">polinômio irredutível: #{@irredutivel.to_s}</text>\n)
          y0 = 54
          # Cabeçalho (colunas).
          rotulos.each_with_index do |rot, j|
            x = margem + largura_celula * (j + 1)
            io << %(<rect x="#{x}" y="#{y0}" width="#{largura_celula}" height="#{altura_celula}" fill="#1a5276"/>\n)
            io << %(<text x="#{x + largura_celula // 2}" y="#{y0 + 20}" text-anchor="middle" font-family="monospace" font-size="12" font-weight="bold" fill="#ffffff">#{rot}</text>\n)
          end
          # Linhas.
          els.each_with_index do |_, i|
            y = y0 + altura_celula * (i + 1)
            x = margem
            io << %(<rect x="#{x}" y="#{y}" width="#{largura_celula}" height="#{altura_celula}" fill="#1a5276"/>\n)
            io << %(<text x="#{x + largura_celula // 2}" y="#{y + 20}" text-anchor="middle" font-family="monospace" font-size="12" font-weight="bold" fill="#ffffff">#{rotulos[i]}</text>\n)
            tab[i].each_with_index do |valor, j|
              cx = margem + largura_celula * (j + 1)
              cor = valor.zero? ? "#f2f2f2" : ((i + j).even? ? "#d6eaf8" : "#ffffff")
              io << %(<rect x="#{cx}" y="#{y}" width="#{largura_celula}" height="#{altura_celula}" fill="#{cor}" stroke="#cccccc" stroke-width="1"/>\n)
              io << %(<text x="#{cx + largura_celula // 2}" y="#{y + 20}" text-anchor="middle" font-family="monospace" font-size="12" fill="#222222">#{valor.to_s}</text>\n)
            end
          end
          io << "</svg>\n"
        end
      end
    end
  end
end
