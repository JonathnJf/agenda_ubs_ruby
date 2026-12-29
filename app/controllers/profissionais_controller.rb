class ProfissionaisController < ApplicationController
  exige_administracao except: %i[ index show ]
  before_action :set_profissional, only: %i[ show edit update destroy ]

  # GET /profissionais or /profissionais.json
  def index
    @profissionais = Profissional.includes(:unidade).order(:nome)
  end

  # GET /profissionais/1 or /profissionais/1.json
  def show
  end

  # GET /profissionais/new
  def new
    @profissional = Profissional.new
  end

  # GET /profissionais/1/edit
  def edit
  end

  # POST /profissionais or /profissionais.json
  def create
    @profissional = Profissional.new(profissional_params)

    respond_to do |format|
      if @profissional.save
        format.html { redirect_to @profissional, notice: "Profissional criado com sucesso." }
        format.json { render :show, status: :created, location: @profissional }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @profissional.errors, status: :unprocessable_content }
      end
    end
  end

  # PATCH/PUT /profissionais/1 or /profissionais/1.json
  def update
    respond_to do |format|
      if @profissional.update(profissional_params)
        format.html { redirect_to @profissional, notice: "Profissional atualizado com sucesso.", status: :see_other }
        format.json { render :show, status: :ok, location: @profissional }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @profissional.errors, status: :unprocessable_content }
      end
    end
  end

  # DELETE /profissionais/1 or /profissionais/1.json
  def destroy
    respond_to do |format|
      if @profissional.destroy
        format.html { redirect_to profissionais_path, notice: "Profissional excluído com sucesso.", status: :see_other }
        format.json { head :no_content }
      else
        format.html { redirect_to @profissional, alert: @profissional.errors.full_messages.to_sentence, status: :see_other }
        format.json { render json: @profissional.errors, status: :unprocessable_content }
      end
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_profissional
      @profissional = Profissional.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def profissional_params
      params.expect(profissional: [ :nome, :registro, :especialidade, :unidade_id ])
    end
end
