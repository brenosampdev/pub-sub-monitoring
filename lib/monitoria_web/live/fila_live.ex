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
      </.header>

      <div class="grid items-start gap-4 sm:grid-cols-2">
        <div class="card card-border bg-base-100 shadow-sm">
          <div class="card-body">
            <h2 class="card-title">Entrar na fila</h2>
            <.form for={@form} id="fila-form" phx-change="validar" phx-submit="entrar">
              <.input field={@form[:nome]} type="text" label="Nome" />
              <.input field={@form[:duvida]} type="textarea" label="Dúvida" />
              <div class="card-actions justify-end">
                <.button variant="primary" phx-disable-with="Entrando...">Entrar na fila</.button>
              </div>
            </.form>
          </div>
        </div>

        <div class="space-y-4">
          <div class="card card-border bg-base-100 shadow-sm">
            <div class="card-body">
              <h2 class="card-title">
                <span class={["status", @atual && "status-success motion-safe:animate-chamada"]}></span>
                Em atendimento
              </h2>
              <p :if={!@atual} class="text-base-content/70">Ninguém em atendimento.</p>
              <div :if={@atual} id="em-atendimento" class="motion-safe:animate-entrar">
                <p class="font-semibold">{@atual.nome}</p>
                <p class="text-base-content/70 break-words">{@atual.duvida}</p>
                <div class="card-actions justify-end">
                  <.button id="concluir" phx-click="concluir">Concluir</.button>
                </div>
              </div>
            </div>
          </div>

          <div class="card card-border bg-base-100 shadow-sm">
            <div class="card-body">
              <h2 class="card-title">
                Aguardando
                <span id="total-aguardando" class="badge badge-neutral">{length(@aguardando)}</span>
              </h2>
              <p :if={@aguardando == []} class="text-base-content/70">Ninguém na fila.</p>
              <ol id="aguardando" class="list">
                <li
                  :for={{atendimento, posicao} <- Enum.with_index(@aguardando, 1)}
                  id={"atendimento-#{atendimento.id}"}
                  class="list-row motion-safe:animate-entrar"
                >
                  <div class="text-3xl font-thin opacity-40 tabular-nums">{posicao}º</div>
                  <div class="min-w-0">
                    <p class="font-semibold">{atendimento.nome}</p>
                    <p class="text-base-content/70 break-words">{atendimento.duvida}</p>
                  </div>
                </li>
              </ol>
              <div class="card-actions justify-end">
                <.button
                  id="chamar-proximo"
                  phx-click="chamar_proximo"
                  disabled={@atual != nil or @aguardando == []}
                >
                  Chamar próximo
                </.button>
              </div>
            </div>
          </div>
        </div>
      </div>
    </Layouts.app>
    """
  end
end
