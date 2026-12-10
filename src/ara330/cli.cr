# ARA 330 — Álgebra Abstrata em Crystal.
#
# CLI (demo, --version, grupo, anel, corpo, polinomio, tabela-svg, serve)
# e servidor web (stdlib HTTP::Server) na porta 3300.
# Uso inválido sai com código 2 e mensagem em português.

require "http/server"
require "json"
require "./grupo"
require "./anel"
require "./corpo"
require "./polinomio"

module Ara330
  VERSION = "1.0.0"

  # Demonstração determinística. A saída exata aparece no README.
  module Demo
    def self.texto : String
      z6 = Grupo::Ciclico.new(6)
      s3 = Grupo::Simetrico.new(3)
      d4 = Grupo::Diedral.new(4)
      t12 = Grupo::Permutacao.transposicao(3, 0, 1)
      t13 = Grupo::Permutacao.transposicao(3, 0, 2)
      prod = t12.compor(t13)
      a3 = s3.alternado
      cosets = Grupo.classes_laterais(s3.elementos, a3)
      z12 = Anel::ZnZ.new(12)
      z7 = Anel::ZnZ.new(7)
      gf8 = Corpo::GFpn.gf8
      x = gf8.elemento([0, 1])
      x2 = gf8.elemento([0, 0, 1])
      f = Polinomio::Poli.new(2, [1, 1, 0, 1])
      g = Polinomio::Poli.new(2, [1, 0, 1])
      h = Polinomio::Poli.new(2, [1, 1])
      s = d4.reflexao(0)
      r = d4.rotacao(1)
      srs = d4.multiplicar(d4.multiplicar(s, r), s)
      sinal = Grupo.sinal_homomorfismo(3)

      String.build do |io|
        io << "ARA 330 — Álgebra Abstrata\n"
        io << "A estrutura por trás da simetria.\n"
        io << "\n"
        io << "== Grupos ==\n"
        io << "Z/6Z (cíclico, ordem #{z6.ordem}): geradores #{z6.geradores.join(", ")}; "
        io << "ordem de 2 é #{z6.ordem_elemento(2)}; ordem de 3 é #{z6.ordem_elemento(3)}\n"
        io << "S_3 (simétrico, ordem #{s3.ordem}): (12)(13) = #{prod.to_s_ciclos}; "
        io << "sinal de #{prod.to_s_ciclos} é +#{prod.sinal}; centro {e}\n"
        io << "D_4 (diedral, ordem #{d4.ordem}): r^4 = e; s² = e; srs = #{srs.to_s}\n"
        io << "Lagrange: |A_3| = #{a3.size} divide |S_3| = #{s3.ordem}; "
        io << "classes laterais de A_3 em S_3: #{cosets.size}\n"
        io << "\n"
        io << "== Anéis ==\n"
        io << "Z/12Z: unidades #{z12.unidades.join(", ")}; inverso de 5 é #{z12.inverso(5)} "
        io << "(5·5 = 25 ≡ 1 mod 12)\n"
        io << "Z/7Z é corpo (7 é primo); inverso de 3 é #{z7.inverso(3)} "
        io << "(3·5 = 15 ≡ 1 mod 7)\n"
        io << "\n"
        io << "== Corpos finitos ==\n"
        io << "GF(2^3) com #{gf8.irredutivel.to_s}: #{gf8.ordem} elementos\n"
        io << "x · x² = #{gf8.produto(x, x2).to_s}; inverso de x é #{gf8.inverso(x).to_s}\n"
        io << "GF(2^3)* é cíclico de ordem 7 (gerado por x, ordem de x é #{gf8.ordem_multiplicativa(x)})\n"
        io << "\n"
        io << "== Polinômios sobre GF(2) ==\n"
        io << "#{f.to_s} é irredutível; derivada de #{f.to_s} é #{f.derivada.to_s}\n"
        io << "mdc(#{g.to_s}, #{h.to_s}) = #{g.mdc(h).to_s}\n"
        io << "\n"
        io << "== Homomorfismos ==\n"
        io << "sinal: S_3 → {±1}; núcleo = A_3 (|A_3| = #{sinal[:nucleo].size}); "
        io << "imagem = {+1, -1}; #{sinal[:quociente]}\n"
      end
    end
  end

  module CLI
    def self.erro_uso(mensagem : String) : Int32
      STDERR.puts mensagem
      STDERR.puts "Uso: ara330 <comando> [opções]"
      STDERR.puts "Comandos: demo, --version, grupo, anel, corpo, polinomio, tabela-svg, serve"
      2
    end

    def self.run(args : Array(String)) : Int32
      return erro_uso("Nenhum comando informado.") if args.empty?
      case args[0]
      when "--version"
        puts "ARA 330 #{VERSION}"
        0
      when "demo"
        print Demo.texto
        0
      when "grupo"
        comando_grupo(args[1..])
      when "anel"
        comando_anel(args[1..])
      when "corpo"
        comando_corpo(args[1..])
      when "polinomio"
        comando_polinomio(args[1..])
      when "tabela-svg"
        puts Corpo::GFpn.gf8.tabela_svg
        0
      when "serve"
        comando_serve(args[1..])
      else
        erro_uso("Comando desconhecido: #{args[0]}")
      end
    end

    def self.comando_grupo(args : Array(String)) : Int32
      return erro_uso("Uso: ara330 grupo <ciclico|simetrico|diedral> <n>") if args.size < 2
      n = args[1].to_i?
      return erro_uso("n deve ser um número inteiro.") if n.nil?
      case args[0]
      when "ciclico"
        c = Grupo::Ciclico.new(n)
        puts "Z/#{n}Z (grupo cíclico aditivo)"
        puts "Ordem: #{c.ordem}"
        puts "Elementos: #{c.elementos.join(", ")}"
        puts "Geradores: #{c.geradores.join(", ")}"
        c.elementos.each do |a|
          puts "Ordem de #{a}: #{c.ordem_elemento(a)}"
        end
        0
      when "simetrico"
        s = Grupo::Simetrico.new(n)
        puts "S_#{n} (grupo simétrico)"
        puts "Ordem: #{s.ordem}"
        puts "Elementos: #{s.elementos.map(&.to_s_ciclos).join(", ")}"
        puts "Centro: #{s.centro.map(&.to_s_ciclos).join(", ")}"
        puts "Alternado A_#{n}: #{s.alternado.map(&.to_s_ciclos).join(", ")}"
        0
      when "diedral"
        d = Grupo::Diedral.new(n)
        puts "D_#{n} (grupo diedral)"
        puts "Ordem: #{d.ordem}"
        puts "Elementos: #{d.elementos.map(&.to_s).join(", ")}"
        puts "Centro: #{d.centro.map(&.to_s).join(", ")}"
        puts "Relações: r^#{n} = e; s² = e; s·r·s = r^-1"
        0
      else
        erro_uso("Tipo de grupo desconhecido: #{args[0]} (use ciclico, simetrico ou diedral)")
      end
    rescue ex : ArgumentError
      erro_uso(ex.message || "Argumento inválido.")
    end

    def self.comando_anel(args : Array(String)) : Int32
      n = args.empty? ? 12 : args[0].to_i?
      return erro_uso("n deve ser um número inteiro.") if n.nil?
      z = Anel::ZnZ.new(n)
      puts "Z/#{n}Z (anel)"
      puts "Unidades: #{z.unidades.join(", ")}"
      z.unidades.each do |a|
        puts "Inverso de #{a}: #{z.inverso(a)}"
      end
      puts "Z/#{n}Z é corpo: #{z.corpo? ? "sim" : "não"}"
      0
    rescue ex : ArgumentError
      erro_uso(ex.message || "Argumento inválido.")
    end

    def self.comando_corpo(args : Array(String)) : Int32
      if args.empty?
        gf8 = Corpo::GFpn.gf8
        puts "GF(2^3) com #{gf8.irredutivel.to_s}: #{gf8.ordem} elementos"
        puts "Elementos: #{gf8.elementos.map(&.to_s).join(", ")}"
        return 0
      end
      p = args[0].to_i?
      return erro_uso("p deve ser um número inteiro.") if p.nil?
      n = args.size > 1 ? args[1].to_i? : 1
      return erro_uso("n deve ser um número inteiro.") if n.nil?
      if n == 1
        gf = Corpo::GFp.new(p)
        puts "GF(#{p}) (corpo primo)"
        puts "Ordem: #{gf.ordem}"
        puts "Elementos: #{(0...p).to_a.join(", ")}"
        puts "Inverso de 2: #{gf.inverso(2)}" if p > 2
      else
        gf = Corpo::GFpn.com_irredutivel(p, n)
        puts "GF(#{p}^#{n}) com #{gf.irredutivel.to_s}: #{gf.ordem} elementos"
        puts "Elementos: #{gf.elementos.map(&.to_s).join(", ")}"
      end
      0
    rescue ex : ArgumentError
      erro_uso(ex.message || "Argumento inválido.")
    end

    def self.comando_polinomio(args : Array(String)) : Int32
      p = args.size > 0 ? args[0].to_i? : 2
      return erro_uso("p deve ser um número inteiro.") if p.nil?
      coefs = args.size > 1 ? args[1].split(",").map { |c| c.to_i? || 0 } : [1, 1, 0, 1]
      f = Polinomio::Poli.new(p, coefs)
      puts "Polinômio sobre GF(#{p}): #{f.to_s}"
      puts "Grau: #{f.grau}"
      puts "Irredutível: #{f.irredutivel? ? "sim" : "não"}"
      puts "Derivada: #{f.derivada.to_s}"
      puts "f(0) = #{f.avalia(0)}; f(1) = #{f.avalia(1)}"
      if args.size > 2
        g = Polinomio::Poli.new(p, args[2].split(",").map { |c| c.to_i? || 0 })
        puts "mdc(#{f.to_s}, #{g.to_s}) = #{f.mdc(g).to_s}"
      end
      0
    rescue ex : ArgumentError
      erro_uso(ex.message || "Argumento inválido.")
    end

    def self.comando_serve(args : Array(String)) : Int32
      porta = 3300
      if args.size == 2 && args[0] == "--port"
        porta = args[1].to_i?
        return erro_uso("A porta deve ser um número inteiro.") if porta.nil?
      elsif !args.empty?
        return erro_uso("Uso: ara330 serve [--port 3300]")
      end
      Web.serve(porta)
      0
    end
  end

  # Servidor web (stdlib HTTP::Server). Rotas:
  #   /  /api/grupo  /api/corpo  /api/polinomio  /api/tabela.svg
  module Web
    def self.grupo_json(tipo : String, n : Int32) : String
      case tipo
      when "ciclico"
        c = Grupo::Ciclico.new(n)
        JSON.build do |json|
          json.object do
            json.field "tipo", "ciclico"
            json.field "n", n
            json.field "ordem", c.ordem
            json.field "elementos", c.elementos
            json.field "geradores", c.geradores
            json.field "ordens", c.elementos.map { |a| c.ordem_elemento(a) }
          end
        end
      when "simetrico"
        s = Grupo::Simetrico.new(n)
        JSON.build do |json|
          json.object do
            json.field "tipo", "simetrico"
            json.field "n", n
            json.field "ordem", s.ordem
            json.field "elementos", s.elementos.map(&.to_s_ciclos)
            json.field "centro", s.centro.map(&.to_s_ciclos)
            json.field "alternado", s.alternado.map(&.to_s_ciclos)
          end
        end
      when "diedral"
        d = Grupo::Diedral.new(n)
        JSON.build do |json|
          json.object do
            json.field "tipo", "diedral"
            json.field "n", n
            json.field "ordem", d.ordem
            json.field "elementos", d.elementos.map(&.to_s)
            json.field "centro", d.centro.map(&.to_s)
          end
        end
      else
        raise ArgumentError.new("tipo de grupo desconhecido: #{tipo} (use ciclico, simetrico ou diedral)")
      end
    end

    def self.corpo_json(p : Int32, n : Int32) : String
      if n == 1
        gf = Corpo::GFp.new(p)
        JSON.build do |json|
          json.object do
            json.field "tipo", "primo"
            json.field "p", p
            json.field "ordem", gf.ordem
            json.field "elementos", (0...p).to_a
          end
        end
      else
        gf = Corpo::GFpn.com_irredutivel(p, n)
        JSON.build do |json|
          json.object do
            json.field "tipo", "extensao"
            json.field "p", p
            json.field "n", n
            json.field "ordem", gf.ordem
            json.field "polinomio", gf.irredutivel.to_s
            json.field "elementos", gf.elementos.map(&.to_s)
            json.field "tabela", gf.tabela.map { |linha| linha.map { |v| gf.int_de_elemento(v) } }
          end
        end
      end
    end

    def self.polinomio_json(p : Int32, a_texto : String, b_texto : String?) : String
      a = Polinomio::Poli.new(p, a_texto.split(",").map(&.to_i))
      b = b_texto ? Polinomio::Poli.new(p, b_texto.split(",").map(&.to_i)) : nil
      JSON.build do |json|
        json.object do
          json.field "p", p
          json.field "polinomio", a.to_s
          json.field "grau", a.grau
          json.field "irredutivel", a.irredutivel?
          json.field "derivada", a.derivada.to_s
          json.field "avalia_0", a.avalia(0)
          json.field "avalia_1", a.avalia(1)
          json.field "mdc", b ? a.mdc(b).to_s : nil
        end
      end
    end

    def self.pagina_inicial : String
      String.build do |io|
        io << "<!DOCTYPE html>\n<html lang=\"pt-BR\">\n<head>\n<meta charset=\"utf-8\">\n"
        io << "<title>ARA 330 — Álgebra Abstrata</title>\n</head>\n<body>\n"
        io << "<h1>ARA 330 — Álgebra Abstrata</h1>\n"
        io << "<p><em>A estrutura por trás da simetria.</em></p>\n"
        io << "<h2>Demonstração</h2>\n<pre>"
        io << Demo.texto
        io << "</pre>\n<h2>API</h2>\n<ul>\n"
        io << "<li><a href=\"/api/grupo?tipo=ciclico&amp;n=6\">/api/grupo?tipo=ciclico&amp;n=6</a></li>\n"
        io << "<li><a href=\"/api/grupo?tipo=simetrico&amp;n=3\">/api/grupo?tipo=simetrico&amp;n=3</a></li>\n"
        io << "<li><a href=\"/api/grupo?tipo=diedral&amp;n=4\">/api/grupo?tipo=diedral&amp;n=4</a></li>\n"
        io << "<li><a href=\"/api/corpo?p=2&amp;n=3\">/api/corpo?p=2&amp;n=3</a></li>\n"
        io << "<li><a href=\"/api/polinomio?p=2&amp;a=1,1,0,1\">/api/polinomio?p=2&amp;a=1,1,0,1</a></li>\n"
        io << "<li><a href=\"/api/tabela.svg\">/api/tabela.svg</a></li>\n"
        io << "</ul>\n<p>por allyxzs</p>\n</body>\n</html>\n"
      end
    end

    def self.responder(context : HTTP::Server::Context)
      request = context.request
      response = context.response
      unless request.method == "GET"
        response.status_code = 405
        response.content_type = "application/json"
        response.print %({"erro": "método não permitido; use GET"})
        return
      end
      query = request.query_params
      begin
        case request.path
        when "/"
          response.content_type = "text/html; charset=utf-8"
          response.print pagina_inicial
        when "/api/grupo"
          tipo = query["tipo"]? || raise ArgumentError.new("parâmetro 'tipo' é obrigatório (ciclico, simetrico ou diedral)")
          n_texto = query["n"]? || raise ArgumentError.new("parâmetro 'n' é obrigatório")
          n = n_texto.to_i? || raise ArgumentError.new("parâmetro 'n' deve ser inteiro")
          response.content_type = "application/json"
          response.print grupo_json(tipo, n)
        when "/api/corpo"
          p_texto = query["p"]? || raise ArgumentError.new("parâmetro 'p' é obrigatório")
          p = p_texto.to_i? || raise ArgumentError.new("parâmetro 'p' deve ser inteiro")
          n = (query["n"]? || "1").to_i? || 1
          response.content_type = "application/json"
          response.print corpo_json(p, n)
        when "/api/polinomio"
          p_texto = query["p"]? || raise ArgumentError.new("parâmetro 'p' é obrigatório")
          p = p_texto.to_i? || raise ArgumentError.new("parâmetro 'p' deve ser inteiro")
          a = query["a"]? || raise ArgumentError.new("parâmetro 'a' é obrigatório (coeficientes separados por vírgula, ex.: 1,0,1,1)")
          response.content_type = "application/json"
          response.print polinomio_json(p, a, query["b"]?)
        when "/api/tabela.svg"
          response.content_type = "image/svg+xml"
          response.print Corpo::GFpn.gf8.tabela_svg
        else
          response.status_code = 404
          response.content_type = "application/json"
          response.print %({"erro": "rota desconhecida"})
        end
      rescue ex : ArgumentError
        response.status_code = 400
        response.content_type = "application/json"
        response.print %({"erro": #{ex.message.to_json}})
      end
    end

    def self.serve(porta : Int32)
      server = HTTP::Server.new do |context|
        responder(context)
      end
      server.bind_tcp("127.0.0.1", porta)
      puts "ARA 330 servindo em http://127.0.0.1:#{porta}"
      server.listen
    end
  end
end
