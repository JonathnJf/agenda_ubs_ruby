# Agenda UBS

[![CI](https://github.com/JonathnJf/agenda_ubs_ruby/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/JonathnJf/agenda_ubs_ruby/actions/workflows/ci.yml)

**Explorando Ruby on Rails** com um problema real: organizar os agendamentos de uma Unidade Básica de Saúde (UBS).

É um projeto de estudo e portfólio, em desenvolvimento. O objetivo é praticar a linguagem Ruby e o framework Rails, indo além do CRUD: integridade dos dados, testes, segurança e regras de negócio. Todos os dados de demonstração são fictícios.

## O que já funciona

- Cadastro de unidades, profissionais, pacientes e agendamentos.
- Validação de CNS (15 dígitos) e CNES (7 dígitos), sem repetição.
- Bloqueio de agendamentos sobrepostos do mesmo paciente ou do mesmo profissional, considerando a duração. Um horário cancelado pode ser remarcado.
- Status mudado por ações: cancelar, marcar como realizado, registrar falta e reabrir. Realizado e falta só depois do horário marcado, e um agendamento encerrado não pode ser editado.
- Login obrigatório e dois perfis de acesso:

| Ação | Recepção | Administração |
|---|:---:|:---:|
| Consultar tudo | ✅ | ✅ |
| Criar e editar pacientes e agendamentos | ✅ | ✅ |
| Cancelar, marcar como realizado e registrar falta | ✅ | ✅ |
| Reabrir agendamentos encerrados | ❌ | ✅ |
| Criar e editar unidades e profissionais | ❌ | ✅ |
| Excluir registros | ❌ | ✅ |

## Tecnologias

- Ruby 3.4 e Rails 8.1
- SQLite
- Hotwire (Turbo) e ERB
- Minitest, Capybara e Selenium
- GitHub Actions, RuboCop, Brakeman e bundler-audit

## Como rodar

Você precisa do Ruby 3.4.13 (veja `.ruby-version`) e do Bundler.

```bash
git clone https://github.com/JonathnJf/agenda_ubs_ruby.git
cd agenda_ubs_ruby
bin/setup --skip-server
bin/rails db:seed
bin/dev
```

Abra http://localhost:3000 e entre com um dos usuários de demonstração. A senha dos dois é `demonstracao`, e eles nunca são criados em produção.

| Perfil | E-mail |
|---|---|
| Recepção | `recepcao@demo.example` |
| Administração | `administracao@demo.example` |

Ainda não há menu: use os endereços `/agendamentos`, `/pacientes`, `/profissionais` e `/unidades`.

## Testes

```bash
bin/rails test          # models, controllers e integração
bin/rails test:system   # telas, com o Google Chrome instalado
bin/ci                  # estilo, segurança e testes, sem os de tela
```

## Decisões técnicas

- **Regras também no banco.** Índices únicos e campos obrigatórios protegem os dados mesmo quando duas requisições chegam juntas, caso em que só a validação do model não basta.
- **Índices únicos parciais nos agendamentos.** Eles ignoram os cancelados, o que permite remarcar o horário sem apagar o histórico.
- **Sobreposição verificada dentro da transação.** Um índice único só pega horários iguais. Para horários que se cruzam, a validação roda com a trava de escrita do SQLite (`BEGIN IMMEDIATE`). Em outro banco, seria preciso outra proteção, como uma *exclusion constraint* no PostgreSQL.
- **Unidade e especialidade copiadas do profissional.** O histórico não muda se ele trocar de unidade.
- **Sessão no banco, sem JWT.** Ao sair, o acesso é revogado na hora.
- **Permissão verificada no servidor.** Esconder botões é só conveniência. Um usuário novo começa com o perfil de menor acesso.
- **Dados pessoais fora dos logs.** Nome, CNS, telefone e data de nascimento aparecem como `[FILTERED]`.

## Próximos passos

- [x] Integridade dos dados e testes
- [x] Login, perfis e proteção de dados pessoais
- [x] Profissionais, conflito de horário e status como ações
- [ ] API v1 com token
- [ ] Agenda do dia, com filtros e paginação
- [ ] Publicação

**Limitações atuais:** a sessão não expira por inatividade, não há tamanho mínimo de senha nem registro de quem acessou cada paciente.
