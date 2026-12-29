require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "downcases and strips email_address" do
    user = User.new(email_address: " DOWNCASED@EXAMPLE.COM ")
    assert_equal("downcased@example.com", user.email_address)
  end

  test "começa no perfil de recepção" do
    assert_predicate User.new, :recepcao?
  end

  test "recusa perfil desconhecido" do
    user = users(:recepcao)
    user.perfil = "diretoria"

    assert_not user.valid?
    assert user.errors.of_kind?(:perfil, :inclusion)
  end
end
