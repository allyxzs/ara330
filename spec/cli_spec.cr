require "./spec_helper"

describe Ara330::Demo do
  it "demo menciona Z/6Z com ordem 6 e geradores 1, 5" do
    Ara330::Demo.texto.should contain "Z/6Z (cíclico, ordem 6): geradores 1, 5"
  end

  it "demo mostra (12)(13) = (132)" do
    Ara330::Demo.texto.should contain "(12)(13) = (132)"
  end

  it "demo mostra D_4 com srs = r^3" do
    Ara330::Demo.texto.should contain "srs = r^3"
  end

  it "demo mostra Lagrange com A_3" do
    Ara330::Demo.texto.should contain "|A_3| = 3 divide |S_3| = 6"
  end

  it "demo mostra unidades de Z/12Z" do
    Ara330::Demo.texto.should contain "Z/12Z: unidades 1, 5, 7, 11"
  end

  it "demo mostra GF(2^3) com 8 elementos" do
    Ara330::Demo.texto.should contain "GF(2^3) com x^3 + x + 1: 8 elementos"
  end

  it "demo mostra x · x² = x + 1 e o inverso de x" do
    Ara330::Demo.texto.should contain "x · x² = x + 1; inverso de x é x^2 + 1"
  end

  it "demo mostra o homomorfismo sinal" do
    Ara330::Demo.texto.should contain "sinal: S_3 → {±1}"
    Ara330::Demo.texto.should contain "S_3/A_3 ≅ C_2"
  end

  it "demo é determinístico" do
    Ara330::Demo.texto.should eq Ara330::Demo.texto
  end
end

describe Ara330::CLI do
  it "--version retorna 0" do
    Ara330::CLI.run(["--version"]).should eq 0
  end

  it "sem comando retorna 2" do
    Ara330::CLI.run([] of String).should eq 2
  end

  it "comando desconhecido retorna 2" do
    Ara330::CLI.run(["comando-inexistente"]).should eq 2
  end

  it "grupo sem n retorna 2" do
    Ara330::CLI.run(["grupo", "ciclico"]).should eq 2
  end

  it "grupo ciclico 6 retorna 0" do
    Ara330::CLI.run(["grupo", "ciclico", "6"]).should eq 0
  end

  it "grupo simetrico 3 retorna 0" do
    Ara330::CLI.run(["grupo", "simetrico", "3"]).should eq 0
  end

  it "anel 12 retorna 0" do
    Ara330::CLI.run(["anel", "12"]).should eq 0
  end

  it "corpo 2 3 retorna 0" do
    Ara330::CLI.run(["corpo", "2", "3"]).should eq 0
  end

  it "polinomio retorna 0" do
    Ara330::CLI.run(["polinomio"]).should eq 0
  end

  it "tabela-svg retorna 0" do
    Ara330::CLI.run(["tabela-svg"]).should eq 0
  end

  it "serve com porta inválida retorna 2" do
    Ara330::CLI.run(["serve", "--port", "abc"]).should eq 2
  end
end
