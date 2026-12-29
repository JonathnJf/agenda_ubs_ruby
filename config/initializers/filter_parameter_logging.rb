# Be sure to restart your server when you modify this file.

# Configure parameters to be partially matched (e.g. passw matches password) and filtered from the log file.
# Use this to limit dissemination of sensitive information.
# See the ActiveSupport::ParameterFilter documentation for supported notations and behaviors.
Rails.application.config.filter_parameters += [
  :passw, :email, :secret, :token, :_key, :crypt, :salt, :certificate, :otp, :ssn, :cvv, :cvc
]

# Dados pessoais dos pacientes (LGPD). O filtro também vale para o SQL no log e para o inspect dos models.
Rails.application.config.filter_parameters += [ :nome, :cns, :telefone, :data_nascimento ]
