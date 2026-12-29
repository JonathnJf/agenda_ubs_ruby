require "test_helper"

class DadosPessoaisNoLogTest < ActionDispatch::IntegrationTest
  DADOS = { nome: "Maria Sigilosa", cns: "100000000000009", data_nascimento: "1991-02-03", telefone: "11988887777" }.freeze

  test "cadastro de paciente não grava dados pessoais no log" do
    sign_in_as users(:recepcao)

    log = capturar_log do
      assert_difference("Paciente.count") do
        post pacientes_url, params: { paciente: { **DADOS, unidade_id: unidades(:one).id } }
      end
    end

    assert_match "[FILTERED]", log
    assert_match "INSERT INTO \"pacientes\"", log
    DADOS.each_value { |valor| assert_no_match valor, log }
  end

  test "inspect do paciente esconde os dados pessoais" do
    texto = Paciente.new(DADOS).full_inspect

    DADOS.each_value { |valor| assert_no_match valor, texto }
  end

  private
    def capturar_log
      saida = StringIO.new
      logger = ActiveSupport::Logger.new(saida, level: :debug)
      Rails.logger.broadcast_to(logger)
      yield
      saida.string
    ensure
      Rails.logger.stop_broadcasting_to(logger)
    end
end
