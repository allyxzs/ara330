# ARA 330 — Álgebra Abstrata: polinômios sobre corpos finitos.
#
# Polinômios com coeficientes em GF(p): soma, produto, divisão com resto,
# mdc (Euclides), derivada formal, avaliação e teste de irredutibilidade.

module Ara330
  module Polinomio
    # Polinômio sobre GF(p). Coeficientes do menor para o maior grau,
    # sem zeros à direita (o polinômio zero é [0]).
    class Poli
      getter p : Int32
      getter coefs : Array(Int32)

      def initialize(@p : Int32, coefs : Array(Int32))
        raise ArgumentError.new("p deve ser >= 2") if @p < 2
        @coefs = normaliza(coefs.map { |c| c % @p })
      end

      private def normaliza(cs : Array(Int32)) : Array(Int32)
        cs = cs.dup
        while cs.size > 1 && cs.last == 0
          cs.pop
        end
        cs
      end

      def self.zero(p : Int32) : Poli
        new(p, [0])
      end

      def self.um(p : Int32) : Poli
        new(p, [1])
      end

      def self.x(p : Int32) : Poli
        new(p, [0, 1])
      end

      def self.constante(p : Int32, c : Int32) : Poli
        new(p, [c])
      end

      # Polinômio sobre GF(2) a partir dos bits (bit i = coef. de x^i).
      def self.de_bits(p : Int32, bits : Int32) : Poli
        cs = [] of Int32
        b = bits
        while b > 0
          cs << (b & 1)
          b >>= 1
        end
        cs = [0] if cs.empty?
        new(p, cs)
      end

      def zero? : Bool
        @coefs == [0]
      end

      def grau : Int32
        zero? ? -1 : @coefs.size - 1
      end

      def monico? : Bool
        !zero? && @coefs.last == 1
      end

      def ==(outro : Poli) : Bool
        @p == outro.p && @coefs == outro.coefs
      end

      def +(outro : Poli) : Poli
        n = {@coefs.size, outro.coefs.size}.max
        cs = (0...n).map { |i| ((@coefs[i]? || 0) + (outro.coefs[i]? || 0)) % @p }
        Poli.new(@p, cs)
      end

      def -(outro : Poli) : Poli
        n = {@coefs.size, outro.coefs.size}.max
        cs = (0...n).map { |i| ((@coefs[i]? || 0) - (outro.coefs[i]? || 0)) % @p }
        Poli.new(@p, cs)
      end

      def *(outro : Poli) : Poli
        return Poli.zero(@p) if zero? || outro.zero?
        cs = Array(Int32).new(@coefs.size + outro.coefs.size - 1, 0)
        @coefs.each_with_index do |a, i|
          outro.coefs.each_with_index do |b, j|
            cs[i + j] = (cs[i + j] + a * b) % @p
          end
        end
        Poli.new(@p, cs)
      end

      # Divisão euclidiana: retorna {quociente, resto}.
      def divmod(outro : Poli) : Tuple(Poli, Poli)
        raise ArgumentError.new("divisão por zero") if outro.zero?
        resto = Poli.new(@p, @coefs)
        quociente = Poli.zero(@p)
        inv_lider = inverso_mod(outro.coefs.last)
        while !resto.zero? && resto.grau >= outro.grau
          k = resto.grau - outro.grau
          coef = (resto.coefs.last * inv_lider) % @p
          termo = Poli.new(@p, Array(Int32).new(k, 0) + [coef])
          quociente = quociente + termo
          resto = resto - (termo * outro)
        end
        {quociente, resto}
      end

      def resto(outro : Poli) : Poli
        divmod(outro)[1]
      end

      # Máximo divisor comum (mônico) pelo algoritmo de Euclides.
      def mdc(outro : Poli) : Poli
        a = self
        b = outro
        while !b.zero?
          _, r = a.divmod(b)
          a = b
          b = r
        end
        return a if a.zero? || a.coefs.last == 1
        inv = inverso_mod(a.coefs.last)
        Poli.new(@p, a.coefs.map { |c| (c * inv) % @p })
      end

      # Derivada formal: d/dx (a_i x^i) = i·a_i x^(i-1).
      def derivada : Poli
        return Poli.zero(@p) if grau <= 0
        cs = (1...@coefs.size).map { |i| (i * @coefs[i]) % @p }
        Poli.new(@p, cs)
      end

      # Avaliação por Horner, mod p.
      def avalia(x : Int32) : Int32
        resultado = 0
        (@coefs.size - 1).downto(0) do |i|
          resultado = (resultado * x + @coefs[i]) % @p
        end
        resultado
      end

      # Irredutível se não tem fator mônico de grau 1..d/2.
      def irredutivel? : Bool
        d = grau
        return false if d <= 0
        return true if d == 1
        (1..(d // 2)).each do |k|
          monicos(k).each do |f|
            return false if resto(f).zero?
          end
        end
        true
      end

      # Todos os polinômios mônicos de grau k sobre GF(p).
      def monicos(k : Int32) : Array(Poli)
        total = @p ** k
        (0...total).map do |m|
          cs = Array(Int32).new(k, 0)
          resto_m = m
          (0...k).each do |i|
            cs[i] = resto_m % @p
            resto_m //= @p
          end
          cs << 1
          Poli.new(@p, cs)
        end
      end

      def to_s : String
        return "0" if zero?
        termos = [] of String
        (@coefs.size - 1).downto(0) do |i|
          c = @coefs[i]
          next if c == 0
          termo = case i
                  when 0 then c.to_s
                  when 1 then c == 1 ? "x" : "#{c}x"
                  else        c == 1 ? "x^#{i}" : "#{c}x^#{i}"
                  end
          termos << termo
        end
        termos.join(" + ")
      end

      # Inverso de a mod p (p primo), por Fermat: a^(p-2).
      private def inverso_mod(a : Int32) : Int32
        resultado = 1
        base = a % @p
        exp = @p - 2
        while exp > 0
          resultado = (resultado * base) % @p if exp.odd?
          base = (base * base) % @p
          exp //= 2
        end
        resultado
      end
    end
  end
end
