class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy

  enum :perfil, { recepcao: "recepcao", administracao: "administracao" }, validate: true

  normalizes :email_address, with: ->(e) { e.strip.downcase }
end
