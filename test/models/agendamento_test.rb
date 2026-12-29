require "test_helper"

class AgendamentoTest < ActiveSupport::TestCase
  setup do
    @existente = agendamentos(:one)
    @agendamento = Agendamento.new(paciente: pacientes(:one), profissional: profissionais(:one),
                                   data_hora: @existente.data_hora + 1.day)
  end

  test "é válido com paciente, profissional e data" do
    assert @agendamento.valid?
  end

  test "começa com status agendado" do
    assert_equal "agendado", Agendamento.new.status
  end

  test "exige data e hora" do
    @agendamento.data_hora = nil

    assert_not @agendamento.valid?
    assert @agendamento.errors.of_kind?(:data_hora, :blank)
  end

  test "exige paciente e profissional" do
    @agendamento.assign_attributes(paciente: nil, profissional: nil)

    assert_not @agendamento.valid?
    assert @agendamento.errors.include?(:paciente)
    assert @agendamento.errors.include?(:profissional)
  end

  test "copia unidade e especialidade do profissional e preserva o histórico" do
    @agendamento.save!
    assert_equal unidades(:one), @agendamento.unidade
    assert_equal "Clínica geral", @agendamento.especialidade

    profissionais(:one).update!(unidade: unidades(:two), especialidade: "Geriatria")
    @agendamento.reload.update!(duracao_minutos: 45)
    assert_equal unidades(:one), @agendamento.unidade
    assert_equal "Clínica geral", @agendamento.especialidade
  end

  test "dura 30 minutos por padrão e aceita de 5 a 240" do
    assert_equal 30, Agendamento.new.duracao_minutos

    { 5 => true, 240 => true, 4 => false, 241 => false, nil => false }.each do |duracao, valido|
      @agendamento.duracao_minutos = duracao
      assert_equal valido, @agendamento.valid?, "duração #{duracao.inspect}"
    end
  end

  test "aceita somente os status conhecidos" do
    Agendamento.statuses.each_key do |status|
      @agendamento.status = status
      assert @agendamento.valid?, "#{status} deveria ser válido"
    end

    @agendamento.status = "inexistente"
    assert_not @agendamento.valid?
    assert @agendamento.errors.of_kind?(:status, :inclusion)
  end

  test "não aceita dois agendamentos do paciente no mesmo horário" do
    @agendamento.data_hora = @existente.data_hora

    assert_not @agendamento.valid?
    assert_includes @agendamento.errors[:data_hora], "paciente já tem agendamento nesse horário"
  end

  test "aceita paciente e profissional diferentes no mesmo horário" do
    @agendamento.assign_attributes(paciente: pacientes(:two), profissional: profissionais(:two), data_hora: @existente.data_hora)

    assert @agendamento.valid?
  end

  test "não aceita dois agendamentos do profissional no mesmo horário" do
    @agendamento.assign_attributes(paciente: pacientes(:two), data_hora: @existente.data_hora)

    assert_not @agendamento.valid?
    assert_equal [ "profissional já tem agendamento nesse horário" ], @agendamento.errors[:data_hora]
  end

  test "considera a duração ao procurar conflitos" do
    # O existente ocupa das 14:00 às 14:30.
    @agendamento.paciente = pacientes(:two)

    [ [ -30, 30, true ], [ -30, 31, false ], [ 15, 5, false ], [ 29, 30, false ], [ 30, 30, true ], [ -60, 240, false ] ].each do |inicio, duracao, valido|
      @agendamento.assign_attributes(data_hora: @existente.data_hora + inicio.minutes, duracao_minutos: duracao)
      assert_equal valido, @agendamento.valid?, "início #{inicio}, duração #{duracao}"
    end
  end

  test "encontra conflito com um agendamento longo que começou bem antes" do
    @existente.update!(duracao_minutos: 240, data_hora: @existente.data_hora - 1.day)
    @agendamento.data_hora = @existente.data_hora + 239.minutes
    assert_not @agendamento.valid?

    @agendamento.data_hora = @existente.data_hora + 240.minutes
    assert @agendamento.valid?
  end

  test "não conflita consigo mesmo ao mudar o horário" do
    assert @existente.update(data_hora: @existente.data_hora + 10.minutes)
  end

  test "aceita remarcar no horário de um agendamento cancelado" do
    @existente.update!(status: "cancelado")
    @agendamento.data_hora = @existente.data_hora

    assert @agendamento.valid?
  end

  test "aceita cancelar um agendamento em horário já remarcado" do
    @existente.update!(status: "cancelado")
    @agendamento.update!(data_hora: @existente.data_hora)

    assert @agendamento.update(status: "cancelado")
  end

  test "não aceita reativar um cancelado se o horário já foi remarcado" do
    @existente.update!(status: "cancelado")
    @agendamento.update!(data_hora: @existente.data_hora)

    assert_not @existente.update(status: "agendado")
    assert_includes @existente.errors[:data_hora], "paciente já tem agendamento nesse horário"
  end

  test "o banco recusa campos obrigatórios nulos" do
    @agendamento.valid?

    %i[ data_hora duracao_minutos especialidade profissional_id status ].each do |campo|
      registro = @agendamento.dup
      registro[campo] = nil

      assert_raises(ActiveRecord::NotNullViolation, "#{campo} deveria ser obrigatório") do
        registro.save!(validate: false)
      end
    end
  end

  test "o banco recusa dois agendamentos ativos do paciente no mesmo horário" do
    @agendamento.assign_attributes(profissional: profissionais(:two), data_hora: @existente.data_hora,
                                   unidade: unidades(:two), especialidade: "Pediatria")

    assert_raises(ActiveRecord::RecordNotUnique) { @agendamento.save!(validate: false) }
  end

  test "o banco aceita vários cancelados e um ativo no mesmo horário" do
    @existente.update!(status: "cancelado")
    @agendamento.assign_attributes(data_hora: @existente.data_hora, status: "cancelado",
                                   unidade: unidades(:one), especialidade: "Clínica geral")
    ativo = @agendamento.dup
    ativo.status = "agendado"

    assert_difference("Agendamento.count", 2) do
      @agendamento.save!(validate: false)
      ativo.save!(validate: false)
    end
  end

  test "o banco recusa dois agendamentos ativos do profissional no mesmo horário" do
    @agendamento.assign_attributes(paciente: pacientes(:two), data_hora: @existente.data_hora,
                                   unidade: unidades(:one), especialidade: "Clínica geral")

    assert_raises(ActiveRecord::RecordNotUnique) { @agendamento.save!(validate: false) }
  end

  test "cancela somente um agendamento em aberto" do
    assert @existente.cancelar
    assert @existente.reload.cancelado?

    assert_not @existente.cancelar
    assert_equal [ "Só é possível cancelar um agendamento em aberto." ], @existente.errors[:base]
  end

  test "realizado e falta só valem depois do horário marcado" do
    { realizar: "realizado", registrar_falta: "faltou" }.each do |acao, status|
      @existente.update!(status: "agendado")

      travel_to @existente.data_hora - 1.minute do
        assert_not @existente.public_send(acao)
        assert_equal [ "O horário do agendamento ainda não chegou." ], @existente.errors[:base]
        assert @existente.reload.agendado?
      end

      travel_to @existente.data_hora do
        assert @existente.public_send(acao)
        assert_equal status, @existente.reload.status
        assert_not @existente.public_send(acao)
      end
    end
  end

  test "reabre um agendamento encerrado" do
    assert_not @existente.reabrir

    @existente.cancelar
    assert @existente.reabrir
    assert @existente.reload.agendado?
  end

  test "não reabre se o horário foi ocupado" do
    @existente.cancelar
    @agendamento.update!(data_hora: @existente.data_hora + 10.minutes)

    assert_not @existente.reabrir
    assert_includes @existente.errors[:data_hora], "profissional já tem agendamento nesse horário"
    assert @existente.reload.cancelado?
  end

  test "não altera um agendamento encerrado" do
    @existente.cancelar

    assert_not @existente.update(duracao_minutos: 60)
    assert_equal [ "Um agendamento encerrado não pode ser alterado." ], @existente.errors[:base]
  end
end
