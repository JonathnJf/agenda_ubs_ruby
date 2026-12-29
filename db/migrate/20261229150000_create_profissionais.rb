class CreateProfissionais < ActiveRecord::Migration[8.1]
  def change
    create_table :profissionais do |t|
      t.string :nome, null: false
      t.string :registro, null: false
      t.string :especialidade, null: false
      t.references :unidade, null: false, foreign_key: true

      t.timestamps
    end
    add_index :profissionais, :registro, unique: true
  end
end
