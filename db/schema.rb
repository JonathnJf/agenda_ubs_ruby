# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_29_150100) do
  create_table "agendamentos", force: :cascade do |t|
    t.integer "paciente_id", null: false
    t.integer "unidade_id", null: false
    t.datetime "data_hora", null: false
    t.string "especialidade", null: false
    t.string "status", default: "agendado", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "profissional_id", null: false
    t.integer "duracao_minutos", default: 30, null: false
    t.index ["paciente_id", "data_hora"], name: "index_agendamentos_ativos_on_paciente_e_data_hora", unique: true, where: "status <> 'cancelado'"
    t.index ["paciente_id"], name: "index_agendamentos_on_paciente_id"
    t.index ["profissional_id", "data_hora"], name: "index_agendamentos_ativos_on_profissional_e_data_hora", unique: true, where: "status <> 'cancelado'"
    t.index ["profissional_id"], name: "index_agendamentos_on_profissional_id"
    t.index ["unidade_id"], name: "index_agendamentos_on_unidade_id"
    t.check_constraint "duracao_minutos BETWEEN 5 AND 240", name: "agendamentos_duracao_minutos"
  end

  create_table "pacientes", force: :cascade do |t|
    t.string "nome", null: false
    t.string "cns", null: false
    t.date "data_nascimento", null: false
    t.string "telefone"
    t.integer "unidade_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cns"], name: "index_pacientes_on_cns", unique: true
    t.index ["unidade_id"], name: "index_pacientes_on_unidade_id"
  end

  create_table "profissionais", force: :cascade do |t|
    t.string "nome", null: false
    t.string "registro", null: false
    t.string "especialidade", null: false
    t.integer "unidade_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["registro"], name: "index_profissionais_on_registro", unique: true
    t.index ["unidade_id"], name: "index_profissionais_on_unidade_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "unidades", force: :cascade do |t|
    t.string "nome", null: false
    t.string "cnes", null: false
    t.string "bairro"
    t.string "telefone"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cnes"], name: "index_unidades_on_cnes", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "perfil", default: "recepcao", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  add_foreign_key "agendamentos", "pacientes"
  add_foreign_key "agendamentos", "profissionais"
  add_foreign_key "agendamentos", "unidades"
  add_foreign_key "pacientes", "unidades"
  add_foreign_key "profissionais", "unidades"
  add_foreign_key "sessions", "users"
end
