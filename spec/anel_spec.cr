require "./spec_helper"

describe Ara330::Anel::ZnZ do
  it "soma em Z/12Z: 7 + 8 = 3" do
    Ara330::Anel::ZnZ.new(12).soma(7, 8).should eq 3
  end

  it "produto em Z/12Z: 5 · 5 = 1" do
    Ara330::Anel::ZnZ.new(12).produto(5, 5).should eq 1
  end

  it "unidades de Z/12Z são 1, 5, 7, 11" do
    Ara330::Anel::ZnZ.new(12).unidades.should eq [1, 5, 7, 11]
  end

  it "inverso de 5 em Z/12Z é 5" do
    Ara330::Anel::ZnZ.new(12).inverso(5).should eq 5
  end

  it "inverso de 3 em Z/7Z é 5" do
    Ara330::Anel::ZnZ.new(7).inverso(3).should eq 5
  end

  it "2 não tem inverso em Z/12Z" do
    Ara330::Anel::ZnZ.new(12).inverso(2).should be_nil
  end

  it "7 é primo e 12 não é" do
    Ara330::Anel::ZnZ.new(7).primo?.should be_true
    Ara330::Anel::ZnZ.new(12).primo?.should be_false
  end

  it "Z/7Z é corpo e Z/12Z não é" do
    Ara330::Anel::ZnZ.new(7).corpo?.should be_true
    Ara330::Anel::ZnZ.new(12).corpo?.should be_false
  end

  it "oposto de 3 em Z/12Z é 9" do
    Ara330::Anel::ZnZ.new(12).oposto(3).should eq 9
  end

  it "potência: 2^4 = 4 em Z/12Z" do
    Ara330::Anel::ZnZ.new(12).potencia(2, 4).should eq 4
  end
end

describe Ara330::Anel do
  it "ideal (3) contém 0, 3, -3, 6 e não contém 4" do
    ideal = Ara330::Anel.ideal_principal(3)
    ideal.should contain 0
    ideal.should contain 3
    ideal.should contain(-3)
    ideal.should contain 6
    ideal.should_not contain 4
  end

  it "quociente Z/(5) tem soma 4 + 3 = 2" do
    Ara330::Anel.quociente_z(5).soma(4, 3).should eq 2
  end
end
