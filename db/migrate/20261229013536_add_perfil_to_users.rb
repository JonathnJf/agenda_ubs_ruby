class AddPerfilToUsers < ActiveRecord::Migration[8.1]
  def change
    # O padrão é o perfil com menos permissões.
    add_column :users, :perfil, :string, null: false, default: "recepcao"
  end
end
