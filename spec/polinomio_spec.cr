require "./spec_helper"

describe Ara330::Polinomio::Poli do
  it "x^3 + x + 1 tem grau 3" do
    Ara330::Polinomio::Poli.new(2, [1, 1, 0, 1]).grau.should eq 3
  end

  it "to_s de x^3 + x + 1" do
    Ara330::Polinomio::Poli.new(2, [1, 1, 0, 1]).to_s.should eq "x^3 + x + 1"
  end

  it "(x + 1)(x + 1) = x^2 + 1 sobre GF(2)" do
    a = Ara330::Polinomio::Poli.new(2, [1, 1])
    (a * a).to_s.should eq "x^2 + 1"
  end

  it "soma: (x^2 + 1) + (x + 1) = x^2 + x sobre GF(2)" do
    a = Ara330::Polinomio::Poli.new(2, [1, 0, 1])
    b = Ara330::Polinomio::Poli.new(2, [1, 1])
    (a + b).to_s.should eq "x^2 + x"
  end

  it "divisão: (x^3 + x + 1) / (x + 1) = x^2 + x resto 1" do
    f = Ara330::Polinomio::Poli.new(2, [1, 1, 0, 1])
    g = Ara330::Polinomio::Poli.new(2, [1, 1])
    q, r = f.divmod(g)
    q.to_s.should eq "x^2 + x"
    r.to_s.should eq "1"
  end

  it "mdc(x^2 + 1, x + 1) = x + 1" do
    a = Ara330::Polinomio::Poli.new(2, [1, 0, 1])
    b = Ara330::Polinomio::Poli.new(2, [1, 1])
    a.mdc(b).to_s.should eq "x + 1"
  end

  it "derivada de x^3 + x + 1 é x^2 + 1" do
    Ara330::Polinomio::Poli.new(2, [1, 1, 0, 1]).derivada.to_s.should eq "x^2 + 1"
  end

  it "avaliação: f(0) = 1 e f(1) = 1 para x^3 + x + 1" do
    f = Ara330::Polinomio::Poli.new(2, [1, 1, 0, 1])
    f.avalia(0).should eq 1
    f.avalia(1).should eq 1
  end

  it "x^3 + x + 1 é irredutível sobre GF(2)" do
    Ara330::Polinomio::Poli.new(2, [1, 1, 0, 1]).irredutivel?.should be_true
  end

  it "x^3 + 1 é redutível sobre GF(2)" do
    Ara330::Polinomio::Poli.new(2, [1, 0, 0, 1]).irredutivel?.should be_false
  end

  it "x^2 + 1 é redutível sobre GF(2)" do
    Ara330::Polinomio::Poli.new(2, [1, 0, 1]).irredutivel?.should be_false
  end

  it "x^2 + x + 1 é irredutível sobre GF(2)" do
    Ara330::Polinomio::Poli.new(2, [1, 1, 1]).irredutivel?.should be_true
  end

  it "polinômio de grau 1 é irredutível" do
    Ara330::Polinomio::Poli.new(2, [1, 1]).irredutivel?.should be_true
  end

  it "há 2 polinômios mônicos de grau 1 sobre GF(2)" do
    Ara330::Polinomio::Poli.new(2, [0]).monicos(1).size.should eq 2
  end
end
