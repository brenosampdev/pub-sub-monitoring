defmodule Monitoria.Repo.Migrations.AddStatusToAtendimentos do
  use Ecto.Migration

  def change do
    alter table(:atendimentos) do
      add :status, :string, default: "aguardando", null: false
    end
  end
end
