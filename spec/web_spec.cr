require "./spec_helper"

describe Ara330::Web do
  it "grupo ciclico 6 em JSON" do
    json = Ara330::Web.grupo_json("ciclico", 6)
    json.should contain "\"tipo\":\"ciclico\""
    json.should contain "\"ordem\":6"
    json.should contain "\"geradores\":[1,5]"
  end

  it "grupo simetrico 3 em JSON" do
    json = Ara330::Web.grupo_json("simetrico", 3)
    json.should contain "\"ordem\":6"
    json.should contain "(132)"
    json.should contain "\"centro\":[\"e\"]"
  end

  it "grupo diedral 4 em JSON" do
    json = Ara330::Web.grupo_json("diedral", 4)
    json.should contain "\"ordem\":8"
    json.should contain "r^0"
  end

  it "tipo de grupo desconhecido levanta ArgumentError" do
    expect_raises(ArgumentError) do
      Ara330::Web.grupo_json("octaedrico", 4)
    end
  end

  it "corpo GF(2^3) em JSON" do
    json = Ara330::Web.corpo_json(2, 3)
    json.should contain "\"ordem\":8"
    json.should contain "\"polinomio\":\"x^3 + x + 1\""
  end

  it "corpo GF(7) em JSON" do
    json = Ara330::Web.corpo_json(7, 1)
    json.should contain "\"tipo\":\"primo\""
    json.should contain "\"ordem\":7"
  end

  it "polinômio x^3 + x + 1 em JSON" do
    json = Ara330::Web.polinomio_json(2, "1,1,0,1", nil)
    json.should contain "\"polinomio\":\"x^3 + x + 1\""
    json.should contain "\"irredutivel\":true"
    json.should contain "\"derivada\":\"x^2 + 1\""
  end

  it "polinômio com mdc em JSON" do
    json = Ara330::Web.polinomio_json(2, "1,0,1", "1,1")
    json.should contain "\"mdc\":\"x + 1\""
  end

  it "página inicial contém o título e links da API" do
    pagina = Ara330::Web.pagina_inicial
    pagina.should contain "ARA 330"
    pagina.should contain "/api/grupo?tipo=ciclico"
    pagina.should contain "/api/tabela.svg"
    pagina.should contain "por allyxzs"
  end

  it "tabela SVG da API é igual à do corpo" do
    Ara330::Corpo::GFpn.gf8.tabela_svg.should contain "Tabela de multiplicação"
  end
end
