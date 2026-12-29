require "test_helper"

# O que a recepção pode fazer está nos testes dos controllers; aqui fica o que ela não pode.
class PermissoesDaRecepcaoTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:recepcao) }

  test "não exclui registros" do
    paciente = Paciente.create!(nome: "Sem agenda", cns: "100000000000004", data_nascimento: "2000-01-01", unidade: unidades(:one))
    unidade = Unidade.create!(nome: "UBS Vazia", cnes: "2222222")
    profissional = Profissional.create!(nome: "Sem agenda", registro: "CRO-SP 000009", especialidade: "Odontologia", unidade: unidades(:one))

    assert_no_difference([ "Agendamento.count", "Paciente.count", "Profissional.count", "Unidade.count" ]) do
      [ agendamento_path(agendamentos(:one)), paciente_path(paciente), profissional_path(profissional), unidade_path(unidade) ].each do |caminho|
        delete caminho
        assert_acesso_negado
      end
    end
  end

  test "consulta unidades, mas não cria nem altera" do
    unidade = unidades(:one)

    get unidades_path
    assert_response :success
    get unidade_path(unidade)
    assert_response :success

    get new_unidade_path
    assert_acesso_negado
    get edit_unidade_path(unidade)
    assert_acesso_negado

    assert_no_difference("Unidade.count") do
      post unidades_path, params: { unidade: { nome: "UBS Nova", cnes: "3333333" } }
    end
    assert_acesso_negado

    assert_no_changes -> { unidade.reload.nome } do
      patch unidade_path(unidade), params: { unidade: { nome: "Outro nome" } }
    end
    assert_acesso_negado
  end

  test "consulta profissionais, mas não cria nem altera" do
    profissional = profissionais(:one)

    [ profissionais_path, profissional_path(profissional) ].each do |caminho|
      get caminho
      assert_response :success
    end

    [ new_profissional_path, edit_profissional_path(profissional) ].each do |caminho|
      get caminho
      assert_acesso_negado
    end

    assert_no_difference("Profissional.count") do
      post profissionais_path, params: { profissional: { nome: "Novo", registro: "CRO-SP 000009", especialidade: "Odontologia", unidade_id: unidades(:one).id } }
    end
    assert_acesso_negado

    assert_no_changes -> { profissional.reload.nome } do
      patch profissional_path(profissional), params: { profissional: { nome: "Outro nome" } }
    end
    assert_acesso_negado
  end

  test "não reabre agendamentos" do
    agendamentos(:one).cancelar

    patch reabrir_agendamento_path(agendamentos(:one))
    assert_acesso_negado
    assert agendamentos(:one).reload.cancelado?
  end

  test "recebe 403 no JSON" do
    delete agendamento_path(agendamentos(:one), format: :json)
    assert_response :forbidden
  end

  test "não vê os botões da administração" do
    caminhos = [ agendamento_path(agendamentos(:one)), paciente_path(pacientes(:one)), profissional_path(profissionais(:one)), profissionais_path, unidade_path(unidades(:one)), unidades_path ]
    restritos = /Excluir|Editar (unidade|profissional)|Nova unidade|Novo profissional/

    caminhos.each do |caminho|
      get caminho
      assert_no_match restritos, response.body
    end

    sign_in_as users(:administracao)
    caminhos.each do |caminho|
      get caminho
      assert_match restritos, response.body
    end
  end

  test "vê o aviso de acesso negado" do
    get new_unidade_path
    follow_redirect!
    assert_select "p", "Somente a administração pode fazer isso."
  end

  private
    def assert_acesso_negado
      assert_redirected_to root_path
      assert_equal "Somente a administração pode fazer isso.", flash[:alert]
    end
end
