class AgendamentosController < ApplicationController
  exige_administracao only: %i[ destroy reabrir ]
  before_action :set_agendamento, except: %i[ index new create ]

  # GET /agendamentos or /agendamentos.json
  def index
    @agendamentos = Agendamento.includes(:paciente, :profissional, :unidade)
  end

  # GET /agendamentos/1 or /agendamentos/1.json
  def show
  end

  # GET /agendamentos/new
  def new
    @agendamento = Agendamento.new
  end

  # GET /agendamentos/1/edit
  def edit
    return if @agendamento.agendado?

    redirect_to @agendamento, alert: "Um agendamento encerrado não pode ser alterado."
  end

  # POST /agendamentos or /agendamentos.json
  def create
    @agendamento = Agendamento.new(agendamento_params)

    respond_to do |format|
      if @agendamento.save
        format.html { redirect_to @agendamento, notice: "Agendamento criado com sucesso." }
        format.json { render :show, status: :created, location: @agendamento }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @agendamento.errors, status: :unprocessable_content }
      end
    end
  end

  # PATCH/PUT /agendamentos/1 or /agendamentos/1.json
  def update
    respond_to do |format|
      if @agendamento.update(agendamento_params)
        format.html { redirect_to @agendamento, notice: "Agendamento atualizado com sucesso.", status: :see_other }
        format.json { render :show, status: :ok, location: @agendamento }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @agendamento.errors, status: :unprocessable_content }
      end
    end
  end

  # DELETE /agendamentos/1 or /agendamentos/1.json
  def destroy
    @agendamento.destroy!

    respond_to do |format|
      format.html { redirect_to agendamentos_path, notice: "Agendamento excluído com sucesso.", status: :see_other }
      format.json { head :no_content }
    end
  end

  # PATCH /agendamentos/1/cancelar
  def cancelar
    responder_mudanca @agendamento.cancelar, "Agendamento cancelado."
  end

  # PATCH /agendamentos/1/realizar
  def realizar
    responder_mudanca @agendamento.realizar, "Atendimento registrado como realizado."
  end

  # PATCH /agendamentos/1/registrar_falta
  def registrar_falta
    responder_mudanca @agendamento.registrar_falta, "Falta registrada."
  end

  # PATCH /agendamentos/1/reabrir
  def reabrir
    responder_mudanca @agendamento.reabrir, "Agendamento reaberto."
  end

  private
    def responder_mudanca(mudou, aviso)
      respond_to do |format|
        if mudou
          format.html { redirect_to @agendamento, notice: aviso, status: :see_other }
          format.json { render :show, status: :ok, location: @agendamento }
        else
          format.html { redirect_to @agendamento, alert: @agendamento.errors.full_messages.to_sentence, status: :see_other }
          format.json { render json: @agendamento.errors, status: :unprocessable_content }
        end
      end
    end

    # Use callbacks to share common setup or constraints between actions.
    def set_agendamento
      @agendamento = Agendamento.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def agendamento_params
      params.expect(agendamento: [ :paciente_id, :profissional_id, :data_hora, :duracao_minutos ])
    end
end
