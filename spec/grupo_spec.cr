require "./spec_helper"

describe Ara330::Grupo::Ciclico do
  it "Z/6Z tem ordem 6" do
    Ara330::Grupo::Ciclico.new(6).ordem.should eq 6
  end

  it "geradores de Z/6Z são 1 e 5" do
    Ara330::Grupo::Ciclico.new(6).geradores.should eq [1, 5]
  end

  it "ordem de 2 em Z/6Z é 3" do
    Ara330::Grupo::Ciclico.new(6).ordem_elemento(2).should eq 3
  end

  it "ordem de 3 em Z/6Z é 2" do
    Ara330::Grupo::Ciclico.new(6).ordem_elemento(3).should eq 2
  end

  it "ordem do neutro é 1" do
    Ara330::Grupo::Ciclico.new(6).ordem_elemento(0).should eq 1
  end

  it "soma em Z/6Z: 4 + 5 = 3" do
    Ara330::Grupo::Ciclico.new(6).soma(4, 5).should eq 3
  end

  it "subgrupo gerado por 2 em Z/6Z é {0, 2, 4}" do
    Ara330::Grupo::Ciclico.new(6).subgrupo_gerado(2).should eq [0, 2, 4]
  end

  it "Z/7Z tem 6 geradores" do
    Ara330::Grupo::Ciclico.new(7).geradores.should eq [1, 2, 3, 4, 5, 6]
  end
end

describe Ara330::Grupo::Permutacao do
  it "identidade tem ordem 1 e sinal +1" do
    e = Ara330::Grupo::Permutacao.identidade(3)
    e.ordem.should eq 1
    e.sinal.should eq 1
    e.to_s_ciclos.should eq "e"
  end

  it "(12)(13) = (132)" do
    t12 = Ara330::Grupo::Permutacao.transposicao(3, 0, 1)
    t13 = Ara330::Grupo::Permutacao.transposicao(3, 0, 2)
    t12.compor(t13).to_s_ciclos.should eq "(132)"
  end

  it "(132) tem ordem 3 e sinal +1" do
    p = Ara330::Grupo::Permutacao.ciclo(3, [0, 2, 1])
    p.to_s_ciclos.should eq "(132)"
    p.ordem.should eq 3
    p.sinal.should eq 1
  end

  it "transposição tem sinal -1" do
    Ara330::Grupo::Permutacao.transposicao(3, 0, 1).sinal.should eq(-1)
  end

  it "inversa de (132) é (123)" do
    p = Ara330::Grupo::Permutacao.ciclo(3, [0, 2, 1])
    p.inversa.to_s_ciclos.should eq "(123)"
  end

  it "p composta com sua inversa é a identidade" do
    p = Ara330::Grupo::Permutacao.ciclo(3, [0, 2, 1])
    p.compor(p.inversa).identidade?.should be_true
  end
end

describe Ara330::Grupo::Simetrico do
  it "S_3 tem ordem 6" do
    Ara330::Grupo::Simetrico.new(3).ordem.should eq 6
  end

  it "S_3 tem 6 elementos" do
    Ara330::Grupo::Simetrico.new(3).elementos.size.should eq 6
  end

  it "centro de S_3 é trivial" do
    Ara330::Grupo::Simetrico.new(3).centro.map(&.to_s_ciclos).should eq ["e"]
  end

  it "A_3 tem ordem 3" do
    Ara330::Grupo::Simetrico.new(3).alternado.size.should eq 3
  end

  it "comutador de (12) e (13) é (123)" do
    s3 = Ara330::Grupo::Simetrico.new(3)
    t12 = Ara330::Grupo::Permutacao.transposicao(3, 0, 1)
    t13 = Ara330::Grupo::Permutacao.transposicao(3, 0, 2)
    s3.comutador(t12, t13).to_s_ciclos.should eq "(123)"
  end

  it "S_4 tem ordem 24" do
    Ara330::Grupo::Simetrico.new(4).ordem.should eq 24
  end
end

describe Ara330::Grupo::Diedral do
  it "D_4 tem ordem 8" do
    Ara330::Grupo::Diedral.new(4).ordem.should eq 8
  end

  it "r^3 · r = e em D_4" do
    d = Ara330::Grupo::Diedral.new(4)
    d.multiplicar(d.rotacao(3), d.rotacao(1)).to_s.should eq "r^0"
  end

  it "s·r·s = r^3 em D_4" do
    d = Ara330::Grupo::Diedral.new(4)
    s = d.reflexao(0)
    r = d.rotacao(1)
    d.multiplicar(d.multiplicar(s, r), s).to_s.should eq "r^3"
  end

  it "s² = e em D_4" do
    d = Ara330::Grupo::Diedral.new(4)
    d.multiplicar(d.reflexao(2), d.reflexao(2)).to_s.should eq "r^0"
  end

  it "centro de D_4 é {e, r²}" do
    Ara330::Grupo::Diedral.new(4).centro.map(&.to_s).should eq ["r^0", "r^2"]
  end

  it "centro de D_3 é trivial" do
    Ara330::Grupo::Diedral.new(3).centro.map(&.to_s).should eq ["r^0"]
  end
end

describe Ara330::Grupo do
  it "(12) e (13) geram S_3" do
    t12 = Ara330::Grupo::Permutacao.transposicao(3, 0, 1)
    t13 = Ara330::Grupo::Permutacao.transposicao(3, 0, 2)
    Ara330::Grupo.fecho_simetrico(3, [t12, t13]).size.should eq 6
  end

  it "A_3 tem 2 classes laterais em S_3" do
    s3 = Ara330::Grupo::Simetrico.new(3)
    classes = Ara330::Grupo.classes_laterais(s3.elementos, s3.alternado)
    classes.size.should eq 2
    classes.each { |c| c.size.should eq 3 }
  end

  it "Lagrange: 3 divide 6" do
    Ara330::Grupo.lagrange_vale?(6, 3).should be_true
  end

  it "Lagrange: 4 não divide 6" do
    Ara330::Grupo.lagrange_vale?(6, 4).should be_false
  end

  it "núcleo do sinal em S_3 é A_3" do
    h = Ara330::Grupo.sinal_homomorfismo(3)
    h[:nucleo].size.should eq 3
    h[:imagem].should eq [1, -1]
    h[:quociente].should eq "S_3/A_3 ≅ C_2"
  end

  it "redução mod 6 tem imagem Z/6Z" do
    h = Ara330::Grupo.reducao_homomorfismo(6)
    h[:imagem].should eq [0, 1, 2, 3, 4, 5]
    h[:quociente].should eq "Z/6Z ≅ Z/6Z"
  end
end
