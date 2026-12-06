defmodule MonitoriaWeb.PageController do
  use MonitoriaWeb, :controller

  def home(conn, _params) do
    redirect(conn, to: ~p"/fila")
  end

  def regras(conn, _params) do
    render(conn, :regras, page_title: "Regras", regras: lista_de_regras())
  end

  defp lista_de_regras do
    [
      %{
        titulo: "Entre na fila",
        descricao: "Informe seu nome (2 a 60 caracteres) e sua dúvida (até 280 caracteres)."
      },
      %{
        titulo: "Ordem de chegada",
        descricao: "Quem entra primeiro é atendido primeiro. A tela mostra a sua posição."
      },
      %{
        titulo: "Um atendimento por vez",
        descricao: "O monitor só chama o próximo depois de concluir o atendimento atual."
      },
      %{
        titulo: "Fique atento à chamada",
        descricao:
          "A fila atualiza sozinha. Quando seu nome estiver em atendimento, procure o monitor."
      },
      %{
        titulo: "Seja objetivo",
        descricao: "Leve o código ou o exercício em que você travou."
      }
    ]
  end
end
