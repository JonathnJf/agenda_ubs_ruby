class Profissional < ApplicationRecord
  belongs_to :unidade
  has_many :agendamentos, dependent: :restrict_with_error

  normalizes :registro, with: ->(registro) { registro.squish.upcase }

  validates :nome, :especialidade, presence: true
  validates :registro, presence: true, uniqueness: true

  def descricao
    "#{nome} – #{especialidade} (#{unidade.nome})"
  end
end
