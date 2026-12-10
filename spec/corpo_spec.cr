require "./spec_helper"

describe Ara330::Corpo::GFp do
  it "soma em GF(7): 5 + 4 = 2" do
    Ara330::Corpo::GFp.new(7).soma(5, 4).should eq 2
  end

  it "produto em GF(7): 3 · 5 = 1" do
    Ara330::Corpo::GFp.new(7).produto(3, 5).should eq 1
  end

  it "inverso de 3 em GF(7) é 5" do
    Ara330::Corpo::GFp.new(7).inverso(3).should eq 5
  end

  it "divisão em GF(7): 6 / 3 = 2" do
    Ara330::Corpo::GFp.new(7).divisao(6, 3).should eq 2
  end

  it "potência em GF(7): 3^2 = 2" do
    Ara330::Corpo::GFp.new(7).potencia(3, 2).should eq 2
  end

  it "GF(4) não existe (4 não é primo)" do
    expect_raises(ArgumentError) do
      Ara330::Corpo::GFp.new(4)
    end
  end
end

describe Ara330::Corpo::GFpn do
  it "GF(2^3) tem 8 elementos" do
    Ara330::Corpo::GFpn.gf8.ordem.should eq 8
    Ara330::Corpo::GFpn.gf8.elementos.size.should eq 8
  end

  it "polinômio de GF(2^3) é x^3 + x + 1" do
    Ara330::Corpo::GFpn.gf8.irredutivel.to_s.should eq "x^3 + x + 1"
  end

  it "x · x² = x + 1 em GF(2^3)" do
    gf8 = Ara330::Corpo::GFpn.gf8
    x = gf8.elemento([0, 1])
    x2 = gf8.elemento([0, 0, 1])
    gf8.produto(x, x2).to_s.should eq "x + 1"
  end

  it "inverso de x em GF(2^3) é x² + 1" do
    gf8 = Ara330::Corpo::GFpn.gf8
    x = gf8.elemento([0, 1])
    gf8.inverso(x).to_s.should eq "x^2 + 1"
  end

  it "x^7 = 1 em GF(2^3)" do
    gf8 = Ara330::Corpo::GFpn.gf8
    x = gf8.elemento([0, 1])
    gf8.potencia(x, 7).to_s.should eq "1"
  end

  it "ordem multiplicativa de x em GF(2^3) é 7" do
    gf8 = Ara330::Corpo::GFpn.gf8
    x = gf8.elemento([0, 1])
    gf8.ordem_multiplicativa(x).should eq 7
  end

  it "tabela de GF(2^3): x · x² = x + 1 (índices 2 e 4)" do
    gf8 = Ara330::Corpo::GFpn.gf8
    gf8.int_de_elemento(gf8.tabela[2][4]).should eq 3
  end

  it "tabela de GF(2^3) é simétrica" do
    gf8 = Ara330::Corpo::GFpn.gf8
    tab = gf8.tabela
    (0...8).each do |i|
      (0...8).each do |j|
        tab[i][j].should eq tab[j][i]
      end
    end
  end

  it "diagonal da tabela de GF(2^3)" do
    gf8 = Ara330::Corpo::GFpn.gf8
    tab = gf8.tabela
    diagonal = (0...8).map { |i| gf8.int_de_elemento(tab[i][i]) }
    diagonal.should eq [0, 1, 4, 5, 6, 7, 2, 3]
  end

  it "GF(2^2) usa x² + x + 1" do
    Ara330::Corpo::GFpn.com_irredutivel(2, 2).irredutivel.to_s.should eq "x^2 + x + 1"
  end

  it "GF(2^3) por busca usa x^3 + x + 1" do
    Ara330::Corpo::GFpn.com_irredutivel(2, 3).irredutivel.to_s.should eq "x^3 + x + 1"
  end

  it "SVG da tabela contém o título e o polinômio" do
    svg = Ara330::Corpo::GFpn.gf8.tabela_svg
    svg.should contain "<svg"
    svg.should contain "</svg>"
    svg.should contain "GF(2^3)"
    svg.should contain "x^3 + x + 1"
    svg.should contain "x^2 + x + 1"
  end
end
