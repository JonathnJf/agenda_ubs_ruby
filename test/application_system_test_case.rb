require "test_helper"
require "capybara/selenium/driver"

# O Chrome 158+ recusa a origem "*" que o Capybara 3.40.0 usa para limpar a sessão
# entre os testes. Nesse caso, limpa os cookies por outro comando.
# Remover quando sair uma versão do Capybara posterior à 3.40.0 com a correção.
module LimpezaDeSessaoChrome
  private
    def execute_cdp(cmd, params = {})
      super
    rescue Selenium::WebDriver::Error::InvalidArgumentError
      raise unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"
      super("Network.clearBrowserCookies")
    end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(LimpezaDeSessaoChrome)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  # O aviso de senha vazada do Chrome aparece depois do login e engole o clique seguinte.
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ] do |options|
    options.add_preference("profile.password_manager_leak_detection", false)
  end
end
