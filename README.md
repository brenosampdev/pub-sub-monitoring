# Fila da Monitoria

Aplicação web para organizar a fila de atendimento de uma monitoria. O aluno informa o nome e a dúvida, entra na fila e acompanha a sua posição. O monitor chama o próximo e conclui o atendimento. Todas as abas abertas na fila se atualizam sozinhas.

Feita com Phoenix 1.8, LiveView, Ecto e MySQL.

## Requisitos

- Elixir 1.17 ou superior (desenvolvido com Elixir 1.20 e Erlang/OTP 29)
- MySQL 8 rodando em `localhost`, na porta padrão 3306

## Banco de dados

1. Confirme que o MySQL está em execução. No Windows, o serviço se chama `MySQL84` na instalação padrão do MySQL 8.4.

2. Ajuste o usuário e a senha do seu MySQL nos dois arquivos de configuração:

   - `config/dev.exs` (banco `monitoria_dev`)
   - `config/test.exs` (banco `monitoria_test`)

   ```elixir
   config :monitoria, Monitoria.Repo,
     username: "root",
     password: "sua_senha",
     hostname: "localhost",
   ```

3. Instale as dependências, crie o banco e rode as migrations:

   ```bash
   mix setup
   ```

   O `mix setup` executa `mix deps.get`, `mix ecto.create`, `mix ecto.migrate` e prepara os assets. Se preferir, rode esses comandos um a um.

São duas migrations: a primeira cria a tabela `atendimentos` com `nome` e `duvida`; a segunda adiciona a coluna `status`, com valor padrão `aguardando`.

Para apagar o banco e criar tudo de novo:

```bash
mix ecto.reset
```

## Como executar

```bash
mix phx.server
```

Depois, abra [http://localhost:4000](http://localhost:4000).

## Páginas

| Rota | O que mostra |
|---|---|
| `/` | Redireciona para `/fila` |
| `/fila` | A fila em tempo real: formulário de entrada, quem está em atendimento, quem aguarda e os botões "Chamar próximo" e "Concluir" |
| `/regras` | Regras da monitoria |
| `/atendimentos` | CRUD de atendimentos, gerado com `mix phx.gen.live` |

## Como ver o tempo real

1. Abra `/fila` em duas janelas do navegador, lado a lado.
2. Em uma delas, entre na fila. O nome aparece nas duas.
3. Clique em "Chamar próximo" e depois em "Concluir". As duas janelas mudam ao mesmo tempo, sem recarregar a página.

## Organização do código

| Módulo | Arquivo | Responsabilidade |
|---|---|---|
| `Monitoria.Fila` | `lib/monitoria/fila.ex` | Contexto: consultas, regras da fila, transições de status e avisos no PubSub |
| `Monitoria.Fila.Atendimento` | `lib/monitoria/fila/atendimento.ex` | Schema e changeset com as validações |
| `MonitoriaWeb.FilaLive` | `lib/monitoria_web/live/fila_live.ex` | LiveView da página `/fila` |
| `MonitoriaWeb.PageController` | `lib/monitoria_web/controllers/page_controller.ex` | Página `/regras` |
| `MonitoriaWeb.AtendimentoLive.*` | `lib/monitoria_web/live/atendimento_live/` | Telas do CRUD gerado |

Regras do atendimento:

- nome obrigatório, de 2 a 60 caracteres;
- dúvida obrigatória, de até 280 caracteres;
- status restrito a `aguardando`, `em_atendimento` e `concluido`, alterado apenas pelo contexto, nunca pelo formulário;
- um atendimento em andamento por vez.

## Testes

```bash
mix test
```

O banco `monitoria_test` é criado e migrado automaticamente.
