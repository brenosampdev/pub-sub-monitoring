defmodule Monitoria.Fila.Atendimento do
  use Ecto.Schema
  import Ecto.Changeset

  schema "atendimentos" do
    field :nome, :string
    field :duvida, :string

    field :status, Ecto.Enum,
      values: [:aguardando, :em_atendimento, :concluido],
      default: :aguardando

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(atendimento, attrs) do
    atendimento
    |> cast(attrs, [:nome, :duvida])
    |> validate_required([:nome, :duvida], message: "não pode ficar em branco")
    |> validate_length(:nome, min: 2, max: 60, message: "deve ter entre 2 e 60 caracteres")
    |> validate_length(:duvida, max: 280, message: "deve ter no máximo 280 caracteres")
  end
end
