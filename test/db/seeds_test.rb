require "test_helper"

class SeedsTest < ActiveSupport::TestCase
  test "cria os dados de demonstração sem duplicar ao rodar de novo" do
    contagens = %w[ Unidade.count Profissional.count Paciente.count Agendamento.count User.count ]

    assert_difference(contagens.zip([ 3, 7, 6, 8, 2 ]).to_h) { Rails.application.load_seed }
    assert_no_difference(contagens) { Rails.application.load_seed }
  end

  test "os usuários de demonstração conseguem entrar" do
    Rails.application.load_seed

    %w[ recepcao administracao ].each do |perfil|
      user = User.authenticate_by(email_address: "#{perfil}@demo.example", password: "demonstracao")
      assert_equal perfil, user&.perfil
    end
  end

  test "não cria usuários de demonstração em produção" do
    ambiente = Rails.env
    Rails.env = "production"

    assert_no_difference("User.count") { Rails.application.load_seed }
  ensure
    Rails.env = ambiente
  end
end
