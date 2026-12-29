module Autorizacao
  extend ActiveSupport::Concern

  included do
    helper_method :administracao?
  end

  class_methods do
    def exige_administracao(**options)
      before_action :verificar_administracao, **options
    end
  end

  private
    def administracao?
      Current.user&.administracao?
    end

    def verificar_administracao
      return if administracao?

      respond_to do |format|
        format.html { redirect_to root_path, alert: "Somente a administração pode fazer isso.", status: :see_other }
        format.json { head :forbidden }
      end
    end
end
