defmodule MonitoriaWeb.FilaLive do
  use MonitoriaWeb, :live_view

  alias Monitoria.Fila
  alias Monitoria.Fila.Atendimento

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      Fila.inscrever()
    end

    {:ok,
     socket
     |> assign(:page_title, "Fila")
     |> assign(:form, novo_form())
     |> carregar_fila()}
  end

  @impl true
  def handle_event("validar", %{"atendimento" => params}, socket) do
    changeset = Fila.change_atendimento(%Atendimento{}, params)
    {:noreply, assign(socket, :form, to_form(changeset, action: :validate))}
  end

  def handle_event("entrar", %{"atendimento" => params}, socket) do
    case Fila.create_atendimento(params) do
      {:ok, _atendimento} ->
        {:noreply, assign(socket, :form, novo_form())}

      {:error, changeset} ->
        {:noreply, assign(socket, :form, to_form(changeset))}
    end
  end

  def handle_event("chamar_proximo", _params, socket) do
    Fila.chamar_proximo()
    {:noreply, socket}
  end

  def handle_event("concluir", _params, socket) do
    Fila.concluir_atual()
    {:noreply, socket}
  end

  @impl true
  def handle_info(:fila_mudou, socket) do
    {:noreply, carregar_fila(socket)}
  end

  defp novo_form do
    %Atendimento{}
    |> Fila.change_atendimento()
    |> to_form()
  end

  defp carregar_fila(socket) do
    socket
    |> assign(:aguardando, Fila.listar_aguardando())
    |> assign(:atual, Fila.atendimento_atual())
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        Fila da Monitoria
        <:subtitle>Entre na fila e acompanhe a sua posição.</:subtitle>
        <:actions>
          <span id="total-aguardando" class="badge badge-lg">
            {length(@aguardando)} aguardando
          </span>
          <span :if={@atual} class="badge badge-lg badge-success">1 em atendimento</span>
        </:actions>
      </.header>

      <div class="grid gap-6 sm:grid-cols-2">
        <section>
          <h2 class="font-semibold">Entrar na fila</h2>
          <.form for={@form} id="fila-form" phx-change="validar" phx-submit="entrar">
            <.input field={@form[:nome]} type="text" label="Nome" />
            <.input field={@form[:duvida]} type="textarea" label="Dúvida" />
            <.button variant="primary" phx-disable-with="Entrando...">Entrar na fila</.button>
          </.form>
        </section>

        <section class="space-y-4">
          <div id="em-atendimento" class="card bg-success text-success-content">
            <div class="card-body">
              <h2 class="text-xs font-bold uppercase tracking-wide">Em atendimento</h2>
              <p :if={!@atual}>Ninguém em atendimento.</p>
              <div :if={@atual} class="flex items-center justify-between gap-4">
                <div class="min-w-0">
                  <p class="text-lg font-semibold">{@atual.nome}</p>
                  <p class="text-sm break-words">{@atual.duvida}</p>
                </div>
                <button id="concluir" class="btn" phx-click="concluir">Concluir</button>
              </div>
            </div>
          </div>

          <div class="card border border-base-300">
            <div class="card-body">
              <div class="flex items-center justify-between gap-4">
                <h2 class="font-semibold">Aguardando</h2>
                <.button
                  id="chamar-proximo"
                  phx-click="chamar_proximo"
                  disabled={@atual != nil or @aguardando == []}
                >
                  Chamar próximo
                </.button>
              </div>
              <p :if={@aguardando == []} class="text-base-content/70">Ninguém na fila.</p>
              <ol id="aguardando" class="space-y-3">
                <li
                  :for={{atendimento, posicao} <- Enum.with_index(@aguardando, 1)}
                  id={"atendimento-#{atendimento.id}"}
                  class="flex gap-3"
                >
                  <span class="badge badge-neutral">{posicao}º</span>
                  <div class="min-w-0">
                    <p class="font-semibold">{atendimento.nome}</p>
                    <p class="text-sm text-base-content/70 break-words">{atendimento.duvida}</p>
                  </div>
                </li>
              </ol>
            </div>
          </div>
        </section>
      </div>
    </Layouts.app>
    """
  end
end
