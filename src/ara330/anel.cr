# ARA 330 — Álgebra Abstrata: anéis.
#
# Aritmética em Z/nZ (soma, produto, inversos, unidades), ideais principais
# de Z e anel quociente Z/(n) ≅ Z/nZ.

module Ara330
  module Anel
    # Anel Z/nZ com as operações usuais.
    class ZnZ
      getter n : Int32

      def initialize(@n : Int32)
        raise ArgumentError.new("n deve ser >= 2") if @n < 2
      end

      def soma(a : Int32, b : Int32) : Int32
        (a + b) % @n
      end

      def produto(a : Int32, b : Int32) : Int32
        (a * b) % @n
      end

      def oposto(a : Int32) : Int32
        (@n - a % @n) % @n
      end

      def potencia(a : Int32, e : Int32) : Int32
        resultado = 1
        base = a % @n
        exp = e
        while exp > 0
          resultado = (resultado * base) % @n if exp.odd?
          base = (base * base) % @n
          exp //= 2
        end
        resultado
      end

      # a é unidade quando mdc(a, n) = 1.
      def unidade?(a : Int32) : Bool
        (a % @n).gcd(@n) == 1
      end

      def unidades : Array(Int32)
        (0...@n).select { |a| unidade?(a) }
      end

      # Inverso multiplicativo (nil quando a não é unidade).
      def inverso(a : Int32) : Int32?
        a = a % @n
        return nil unless unidade?(a)
        # Algoritmo de Euclides estendido.
        t, novo_t = 0, 1
        r, novo_r = @n, a
        while novo_r != 0
          q = r // novo_r
          t, novo_t = novo_t, t - q * novo_t
          r, novo_r = novo_r, r - q * novo_r
        end
        t % @n
      end

      # Teste de primalidade (divisão por tentativa).
      def primo? : Bool
        return false if @n < 2
        return true if @n == 2 || @n == 3
        return false if @n.even?
        i = 3
        while i * i <= @n
          return false if @n % i == 0
          i += 2
        end
        true
      end

      # Z/nZ é corpo se e somente se n é primo.
      def corpo? : Bool
        primo?
      end
    end

    # Ideal principal (d) de Z, listado no intervalo [-limite, limite].
    def self.ideal_principal(d : Int32, limite : Int32 = 30) : Array(Int32)
      (-limite..limite).select { |x| x % d == 0 }
    end

    # Anel quociente Z/(n): representantes 0..n-1 com soma e produto mod n.
    def self.quociente_z(n : Int32) : ZnZ
      ZnZ.new(n)
    end
  end
end
