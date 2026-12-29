require "test_helper"

class ProfissionalTest < ActiveSupport::TestCase
  setup do
    @profissional = Profissional.new(nome: "Nova", registro: "COREN-SP 000003", especialidade: "Enfermagem", unidade: unidades(:one))
  end

  test "é válido com nome, registro, especialidade e unidade" do
    assert @profissional.valid?
  end

  test "exige todos os campos" do
    profissional = Profissional.new

    assert_not profissional.valid?
    %i[ nome registro especialidade ].each { |campo| assert profissional.errors.of_kind?(campo, :blank), campo.to_s }
    assert profissional.errors.include?(:unidade)
  end

  test "não aceita registro repetido, mesmo escrito de outro jeito" do
    @profissional.registro = "  crm-sp   000001 "

    assert_not @profissional.valid?
    assert @profissional.errors.of_kind?(:registro, :taken)
  end

  test "o banco recusa registro repetido" do
    @profissional.registro = profissionais(:one).registro

    assert_raises(ActiveRecord::RecordNotUnique) { @profissional.save!(validate: false) }
  end

  test "não é excluído se tiver agendamentos" do
    assert_no_difference("Profissional.count") { profissionais(:one).destroy }
    assert profissionais(:one).errors.any?
  end
end
