require "test_helper"

class ProfissionaisControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in_as users(:administracao)
    @profissional = profissionais(:one)
  end

  test "should get index" do
    get profissionais_url
    assert_response :success
  end

  test "should get new" do
    get new_profissional_url
    assert_response :success
  end

  test "should create profissional" do
    assert_difference("Profissional.count") do
      post profissionais_url, params: { profissional: { nome: "Novo", registro: "CRO-SP 000009", especialidade: "Odontologia", unidade_id: unidades(:one).id } }
    end

    assert_redirected_to profissional_url(Profissional.last)
  end

  test "should show profissional" do
    get profissional_url(@profissional)
    assert_response :success
  end

  test "should get edit" do
    get edit_profissional_url(@profissional)
    assert_response :success
  end

  test "should update profissional" do
    patch profissional_url(@profissional), params: { profissional: { nome: @profissional.nome, especialidade: "Geriatria" } }
    assert_redirected_to profissional_url(@profissional)
  end

  test "should destroy profissional" do
    profissional = Profissional.create!(nome: "Sem agenda", registro: "CRO-SP 000009", especialidade: "Odontologia", unidade: unidades(:one))

    assert_difference("Profissional.count", -1) do
      delete profissional_url(profissional)
    end

    assert_redirected_to profissionais_url
  end

  test "should not destroy profissional with agendamentos" do
    assert_no_difference("Profissional.count") do
      delete profissional_url(@profissional)
    end

    assert_redirected_to profissional_url(@profissional)
    assert flash[:alert].present?
  end
end
