# Dados fictícios de demonstração. Pode rodar mais de uma vez sem duplicar: bin/rails db:seed
# Os CNS começam com 0, o que não existe em cartões reais.

unidades = [
  { cnes: "0000001", nome: "UBS Vila Esperança", bairro: "Vila Esperança", telefone: "1100000001" },
  { cnes: "0000002", nome: "UBS Jardim das Flores", bairro: "Jardim das Flores", telefone: "1100000002" },
  { cnes: "0000003", nome: "UBS Parque do Lago", bairro: "Parque do Lago", telefone: "1100000003" }
].map do |dados|
  Unidade.find_or_create_by!(cnes: dados[:cnes]) { |unidade| unidade.assign_attributes(dados) }
end

pacientes = [
  [ "Ana Exemplo", "1985-03-12" ],
  [ "Bruno Exemplo", "1972-07-30" ],
  [ "Carla Exemplo", "2018-11-05" ],
  [ "Diego Exemplo", "1996-01-22" ],
  [ "Elisa Exemplo", "1950-09-17" ],
  [ "Fábio Exemplo", "2004-06-08" ]
].map.with_index(1) do |(nome, data_nascimento), numero|
  Paciente.find_or_create_by!(cns: numero.to_s.rjust(15, "0")) do |paciente|
    paciente.assign_attributes(nome: nome, data_nascimento: data_nascimento,
                               telefone: "119#{numero.to_s.rjust(8, "0")}",
                               unidade: unidades[(numero - 1) % unidades.size])
  end
end

# Um profissional por especialidade em cada unidade. Os registros também são fictícios.
profissionais = [
  [ "Gabriela Exemplo", "Clínica geral", 0 ],
  [ "Heitor Exemplo", "Odontologia", 0 ],
  [ "Isabela Exemplo", "Ginecologia", 0 ],
  [ "João Exemplo", "Clínica geral", 1 ],
  [ "Karina Exemplo", "Odontologia", 1 ],
  [ "Lucas Exemplo", "Pediatria", 2 ],
  [ "Marina Exemplo", "Enfermagem", 2 ]
].map.with_index(1) do |(nome, especialidade, unidade), numero|
  Profissional.find_or_create_by!(registro: "DEMO #{numero.to_s.rjust(6, "0")}") do |profissional|
    profissional.assign_attributes(nome: nome, especialidade: especialidade, unidade: unidades[unidade])
  end
end

dia_anterior = Date.current.prev_weekday
proximo_dia = Date.current.next_weekday

[
  [ 0, "Clínica geral", dia_anterior, "09:00", "realizado" ],
  [ 1, "Odontologia", dia_anterior, "10:30", "faltou" ],
  [ 2, "Pediatria", dia_anterior, "14:00", "realizado" ],
  [ 3, "Clínica geral", proximo_dia, "08:30", "cancelado" ],
  [ 3, "Odontologia", proximo_dia, "08:30", "agendado" ],
  [ 0, "Ginecologia", proximo_dia, "09:00", "agendado" ],
  [ 4, "Clínica geral", proximo_dia, "10:00", "agendado" ],
  [ 5, "Enfermagem", proximo_dia, "15:30", "agendado" ]
].each do |indice, especialidade, dia, hora, status|
  paciente = pacientes[indice]
  profissional = profissionais.find { |p| p.unidade == paciente.unidade && p.especialidade == especialidade }

  Agendamento.find_or_create_by!(paciente: paciente, especialidade: especialidade) do |agendamento|
    agendamento.assign_attributes(profissional: profissional, status: status,
                                  data_hora: Time.zone.parse("#{dia} #{hora}"))
  end
end

# Usuários de demonstração, um por perfil. A senha é pública, então nunca são criados em produção.
unless Rails.env.production?
  %w[ recepcao administracao ].each do |perfil|
    User.find_or_create_by!(email_address: "#{perfil}@demo.example") do |user|
      user.assign_attributes(perfil: perfil, password: "demonstracao")
    end
  end
end
