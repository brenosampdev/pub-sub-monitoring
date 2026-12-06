defmodule MonitoriaWeb.PageControllerTest do
  use MonitoriaWeb.ConnCase

  test "GET /", %{conn: conn} do
    conn = get(conn, ~p"/")
    assert redirected_to(conn) == ~p"/fila"
  end
end
