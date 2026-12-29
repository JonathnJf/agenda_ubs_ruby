require "test_helper"

class AcessoSemLoginTest < ActionDispatch::IntegrationTest
  test "páginas do sistema levam para o login" do
    [ root_path, agendamentos_path, pacientes_path, profissionais_path, unidades_path, paciente_path(pacientes(:one)) ].each do |caminho|
      get caminho
      assert_redirected_to new_session_path, "#{caminho} deveria exigir login"
    end
  end

  test "JSON não expõe pacientes" do
    get pacientes_path(format: :json)

    assert_redirected_to new_session_path
    assert_no_match pacientes(:one).cns, response.body
  end

  test "não altera dados" do
    assert_no_difference("Agendamento.count") { delete agendamento_path(agendamentos(:one)) }
    assert_redirected_to new_session_path
  end

  test "depois do login volta para a página pedida" do
    get pacientes_url
    post session_path, params: { email_address: users(:recepcao).email_address, password: "password" }

    assert_redirected_to pacientes_url
  end

  test "verificação de saúde continua pública" do
    get rails_health_check_path
    assert_response :success
  end
end
