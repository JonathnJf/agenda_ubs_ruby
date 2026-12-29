class Agendamento < ApplicationRecord
  DURACAO_EM_MINUTOS = 5..240

  belongs_to :paciente
  belongs_to :profissional
  belongs_to :unidade

  enum :status, %w[ agendado realizado cancelado faltou ].index_by(&:itself), validate: true

  # Unidade e especialidade ficam gravadas no agendamento para o histórico não mudar com o profissional.
  before_validation :copiar_dados_do_profissional, if: :will_save_change_to_profissional_id?

  validates :data_hora, :especialidade, presence: true
  validates :duracao_minutos, numericality: { only_integer: true, in: DURACAO_EM_MINUTOS }
  validate :encerrado_nao_muda, on: :update
  # O save valida dentro da transação, que no SQLite já começa com a trava de escrita (BEGIN IMMEDIATE).
  # Por isso duas requisições simultâneas não passam juntas por esta verificação.
  validate :horario_livre, if: :ocupa_novo_horario?

  def termina_em
    data_hora + duracao_minutos.minutes
  end

  def iniciado?
    data_hora <= Time.current
  end

  def cancelar
    mudar_status("cancelado") { "Só é possível cancelar um agendamento em aberto." unless agendado? }
  end

  def realizar
    mudar_status("realizado") { impedimento_para_encerrar }
  end

  def registrar_falta
    mudar_status("faltou") { impedimento_para_encerrar }
  end

  def reabrir
    mudar_status("agendado") { "O agendamento já está em aberto." if agendado? }
  end

  private
    # O bloco devolve o motivo que impede a mudança, ou nil. Roda com o registro recarregado e travado.
    def mudar_status(novo_status)
      with_lock do
        if (impedimento = yield)
          errors.add(:base, impedimento)
          false
        else
          update(status: novo_status)
        end
      end
    end

    def impedimento_para_encerrar
      if !agendado?
        "O agendamento já foi encerrado."
      elsif !iniciado?
        "O horário do agendamento ainda não chegou."
      end
    end

    def copiar_dados_do_profissional
      return unless profissional

      self.unidade = profissional.unidade
      self.especialidade = profissional.especialidade
    end

    def encerrado_nao_muda
      return if status_in_database == "agendado" || (changed - %w[ status updated_at ]).empty?

      errors.add(:base, "Um agendamento encerrado não pode ser alterado.")
    end

    def ocupa_novo_horario?
      return false if cancelado? || data_hora.nil? || !DURACAO_EM_MINUTOS.cover?(duracao_minutos)

      new_record? || status_in_database == "cancelado" ||
        (changed & %w[ data_hora duracao_minutos paciente_id profissional_id ]).any?
    end

    def horario_livre
      errors.add(:data_hora, "paciente já tem agendamento nesse horário") if conflito?(paciente_id: paciente_id)
      errors.add(:data_hora, "profissional já tem agendamento nesse horário") if conflito?(profissional_id: profissional_id)
    end

    # Só pode haver sobreposição com quem começa antes do fim deste e, no máximo, uma duração máxima antes do início.
    def conflito?(filtro)
      inicio_mais_cedo = data_hora - DURACAO_EM_MINUTOS.max.minutes

      Agendamento.not_cancelado.where(filtro).where.not(id: id)
                 .where(data_hora: inicio_mais_cedo...termina_em)
                 .any? { |outro| outro.termina_em > data_hora }
    end
end
