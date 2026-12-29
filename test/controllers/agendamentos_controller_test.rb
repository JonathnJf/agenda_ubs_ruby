require "test_helper"

class AgendamentosControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in_as users(:recepcao)
    @agendamento = agendamentos(:one)
  end

  test "should get index" do
    get agendamentos_url
    assert_response :success
    assert_select "#agendamentos", /Paciente Um/
    assert_select "#agendamentos", /UBS Centro/
    assert_select "#agendamentos", %r{21/12/2026 às 14:00}
  end

  test "should get new" do
    get new_agendamento_url
    assert_response :success
  end

  test "should create agendamento" do
    assert_difference("Agendamento.count") do
      post agendamentos_url, params: { agendamento: { data_hora: @agendamento.data_hora + 1.day, duracao_minutos: 30, paciente_id: @agendamento.paciente_id, profissional_id: @agendamento.profissional_id } }
    end

    assert_redirected_to agendamento_url(Agendamento.last)
  end

  test "should show agendamento" do
    get agendamento_url(@agendamento)
    assert_response :success
  end

  test "should get edit" do
    get edit_agendamento_url(@agendamento)
    assert_response :success
  end

  test "should update agendamento" do
    patch agendamento_url(@agendamento), params: { agendamento: { data_hora: @agendamento.data_hora, duracao_minutos: 30, paciente_id: @agendamento.paciente_id, profissional_id: @agendamento.profissional_id } }
    assert_redirected_to agendamento_url(@agendamento)
  end

  test "should destroy agendamento" do
    sign_in_as users(:administracao)
    assert_difference("Agendamento.count", -1) do
      delete agendamento_url(@agendamento)
    end

    assert_redirected_to agendamentos_url
  end

  test "formulário não muda status, unidade nem especialidade" do
    patch agendamento_url(@agendamento), params: { agendamento: { duracao_minutos: 45, status: "realizado", unidade_id: unidades(:two).id, especialidade: "Outra" } }

    @agendamento.reload
    assert_equal 45, @agendamento.duracao_minutos
    assert @agendamento.agendado?
    assert_equal unidades(:one), @agendamento.unidade
    assert_equal "Clínica geral", @agendamento.especialidade
  end

  test "mostra o conflito de horário" do
    post agendamentos_url, params: { agendamento: { data_hora: @agendamento.data_hora + 10.minutes, paciente_id: pacientes(:two).id, profissional_id: @agendamento.profissional_id } }

    assert_response :unprocessable_content
    assert_select "li", /profissional já tem agendamento nesse horário/
  end

  test "muda o status pelas ações" do
    travel_to @agendamento.data_hora + 1.hour
    sign_in_as users(:recepcao)

    { cancelar: "cancelado", realizar: "realizado", registrar_falta: "faltou" }.each do |acao, status|
      @agendamento.update!(status: "agendado")
      patch url_for([ acao, @agendamento ])

      assert_redirected_to agendamento_url(@agendamento)
      assert flash[:notice].present?
      assert_equal status, @agendamento.reload.status
    end
  end

  test "explica por que a ação não foi feita" do
    travel_to @agendamento.data_hora - 1.hour
    sign_in_as users(:recepcao)

    patch realizar_agendamento_url(@agendamento)
    assert_equal "O horário do agendamento ainda não chegou.", flash[:alert]

    patch realizar_agendamento_url(@agendamento, format: :json)
    assert_response :unprocessable_content
    assert @agendamento.reload.agendado?
  end

  test "administração reabre um agendamento" do
    @agendamento.cancelar
    sign_in_as users(:administracao)

    patch reabrir_agendamento_url(@agendamento)
    assert @agendamento.reload.agendado?
  end

  test "agendamento encerrado não abre para edição" do
    @agendamento.cancelar

    get edit_agendamento_url(@agendamento)
    assert_redirected_to agendamento_url(@agendamento)
    patch agendamento_url(@agendamento), params: { agendamento: { duracao_minutos: 60 } }
    assert_response :unprocessable_content
  end

  test "mostra só as ações possíveis" do
    travel_to @agendamento.data_hora - 1.hour
    sign_in_as users(:recepcao)
    get agendamento_url(@agendamento)
    assert_select "button", "Cancelar agendamento"
    assert_select "button", text: "Marcar como realizado", count: 0

    travel_to @agendamento.data_hora
    get agendamento_url(@agendamento)
    assert_select "button", "Marcar como realizado"
    assert_select "button", "Registrar falta"

    @agendamento.cancelar
    get agendamento_url(@agendamento)
    assert_select "button", text: /Cancelar|Marcar|Registrar|Reabrir/, count: 0
    assert_select "a", text: "Editar agendamento", count: 0
  end
end
