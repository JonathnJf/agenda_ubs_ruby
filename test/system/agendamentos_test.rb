require "application_system_test_case"

class AgendamentosTest < ApplicationSystemTestCase
  setup do
    visit root_url
    fill_in "E-mail", with: users(:recepcao).email_address
    fill_in "Senha", with: "password"
    click_on "Entrar"
    assert_button "Sair"
  end

  test "marca um agendamento a partir da página inicial" do
    assert_selector "h1", text: "Agendamentos"

    click_on "Novo agendamento"
    select "Paciente Um", from: "Paciente"
    select "Profissional Um – Clínica geral (UBS Centro)", from: "Profissional"
    fill_in "Data e hora", with: Time.zone.local(2027, 1, 15, 9, 30)
    click_on "Criar Agendamento"

    assert_text "Agendamento criado com sucesso."
    assert_text "15/01/2027 às 09:30"
    assert_text "Clínica geral"

    click_on "Cancelar agendamento"
    assert_text "Agendamento cancelado."
  end

  test "mostra os erros ao salvar sem preencher" do
    visit new_agendamento_url
    click_on "Criar Agendamento"

    assert_text "Não foi possível salvar o agendamento"
    assert_text "Data e hora não pode ficar em branco"
  end
end
