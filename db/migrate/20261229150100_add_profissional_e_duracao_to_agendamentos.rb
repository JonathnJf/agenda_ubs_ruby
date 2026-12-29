class AddProfissionalEDuracaoToAgendamentos < ActiveRecord::Migration[8.1]
  class Agendamento < ActiveRecord::Base
    self.table_name = "agendamentos"
  end

  class Profissional < ActiveRecord::Base
    self.table_name = "profissionais"
  end

  def change
    add_reference :agendamentos, :profissional, foreign_key: { to_table: :profissionais }
    add_column :agendamentos, :duracao_minutos, :integer, null: false, default: 30
    add_check_constraint :agendamentos, "duracao_minutos BETWEEN 5 AND 240", name: "agendamentos_duracao_minutos"

    reversible { |direcao| direcao.up { preencher_profissionais } }

    change_column_null :agendamentos, :profissional_id, false
    add_index :agendamentos, [ :profissional_id, :data_hora ],
              unique: true,
              where: "status <> 'cancelado'",
              name: "index_agendamentos_ativos_on_profissional_e_data_hora"
  end

  private
    # Agendamentos antigos não tinham profissional. Cria um provisório por unidade e especialidade,
    # e mais de um quando havia agendamentos no mesmo horário.
    def preencher_profissionais
      Agendamento.reset_column_information
      Profissional.reset_column_information

      Agendamento.order(:id).group_by { |a| [ a.unidade_id, a.especialidade, a.data_hora ] }.each_value do |simultaneos|
        simultaneos.each.with_index(1) do |agendamento, numero|
          registro = "PROVISORIO-#{agendamento.unidade_id}-#{agendamento.especialidade}-#{numero}".upcase
          profissional = Profissional.find_or_create_by!(registro: registro) do |novo|
            novo.assign_attributes(nome: "Profissional não informado", especialidade: agendamento.especialidade,
                                   unidade_id: agendamento.unidade_id)
          end
          agendamento.update_columns(profissional_id: profissional.id)
        end
      end
    end
end
