defmodule Monitoria.Fila do
  @moduledoc """
  The Fila context.
  """

  import Ecto.Query, warn: false
  alias Monitoria.Repo

  alias Monitoria.Fila.Atendimento

  @topico "fila"

  @doc """
  Returns the list of atendimentos.

  ## Examples

      iex> list_atendimentos()
      [%Atendimento{}, ...]

  """
  def list_atendimentos do
    Repo.all(Atendimento)
  end

  @doc """
  Gets a single atendimento.

  Raises `Ecto.NoResultsError` if the Atendimento does not exist.

  ## Examples

      iex> get_atendimento!(123)
      %Atendimento{}

      iex> get_atendimento!(456)
      ** (Ecto.NoResultsError)

  """
  def get_atendimento!(id), do: Repo.get!(Atendimento, id)

  @doc """
  Creates a atendimento.

  ## Examples

      iex> create_atendimento(%{field: value})
      {:ok, %Atendimento{}}

      iex> create_atendimento(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_atendimento(attrs) do
    %Atendimento{}
    |> Atendimento.changeset(attrs)
    |> Repo.insert()
    |> avisar()
  end

  @doc """
  Updates a atendimento.

  ## Examples

      iex> update_atendimento(atendimento, %{field: new_value})
      {:ok, %Atendimento{}}

      iex> update_atendimento(atendimento, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_atendimento(%Atendimento{} = atendimento, attrs) do
    atendimento
    |> Atendimento.changeset(attrs)
    |> Repo.update()
    |> avisar()
  end

  @doc """
  Deletes a atendimento.

  ## Examples

      iex> delete_atendimento(atendimento)
      {:ok, %Atendimento{}}

      iex> delete_atendimento(atendimento)
      {:error, %Ecto.Changeset{}}

  """
  def delete_atendimento(%Atendimento{} = atendimento) do
    atendimento
    |> Repo.delete()
    |> avisar()
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking atendimento changes.

  ## Examples

      iex> change_atendimento(atendimento)
      %Ecto.Changeset{data: %Atendimento{}}

  """
  def change_atendimento(%Atendimento{} = atendimento, attrs \\ %{}) do
    Atendimento.changeset(atendimento, attrs)
  end

  @doc """
  Lista quem está aguardando, em ordem de chegada.
  """
  def listar_aguardando do
    Atendimento
    |> where([a], a.status == :aguardando)
    |> order_by([a], asc: a.inserted_at, asc: a.id)
    |> Repo.all()
  end

  @doc """
  Devolve o atendimento em andamento, ou `nil` se não houver.
  """
  def atendimento_atual do
    Atendimento
    |> where([a], a.status == :em_atendimento)
    |> first()
    |> Repo.one()
  end

  @doc """
  Chama o primeiro da fila, desde que ninguém esteja em atendimento.
  """
  def chamar_proximo do
    chamar(atendimento_atual(), listar_aguardando())
  end

  defp chamar(nil, [%Atendimento{status: :aguardando} = proximo | _resto]) do
    mudar_status(proximo, :em_atendimento)
  end

  defp chamar(nil, []) do
    {:error, :fila_vazia}
  end

  defp chamar(%Atendimento{}, _aguardando) do
    {:error, :ja_em_atendimento}
  end

  @doc """
  Conclui o atendimento em andamento.
  """
  def concluir_atual do
    concluir(atendimento_atual())
  end

  defp concluir(%Atendimento{status: :em_atendimento} = atual) do
    mudar_status(atual, :concluido)
  end

  defp concluir(nil) do
    {:error, :ninguem_em_atendimento}
  end

  defp mudar_status(atendimento, status) do
    atendimento
    |> Ecto.Changeset.change(status: status)
    |> Repo.update()
    |> avisar()
  end

  @doc """
  Inscreve o processo atual nos avisos de mudança da fila.
  """
  def inscrever do
    Phoenix.PubSub.subscribe(Monitoria.PubSub, @topico)
  end

  defp avisar({:ok, atendimento}) do
    Phoenix.PubSub.broadcast(Monitoria.PubSub, @topico, :fila_mudou)
    {:ok, atendimento}
  end

  defp avisar({:error, motivo}) do
    {:error, motivo}
  end
end
