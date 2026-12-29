json.extract! agendamento, :id, :paciente_id, :profissional_id, :unidade_id, :data_hora, :duracao_minutos, :especialidade, :status, :created_at, :updated_at
json.url agendamento_url(agendamento, format: :json)
