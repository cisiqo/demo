defmodule DemoWeb.Plugs.OperationLogger do
  import Plug.Conn

  alias Demo.Repo
  alias Demo.Management.OperationLog

  require Logger

  def init(opts), do: opts

  def call(conn, _opts) do
    user_id = get_user_id(conn)

    if user_id != nil do
      Task.Supervisor.start_child(Demo.LogTaskSupervisor, fn ->
        log_operation(conn, user_id)
      end)
    end

    conn
  end

  def on_mount(:log, _params, session, socket) do
    user_id = session["user_id"]

    %OperationLog{}
    |> OperationLog.changeset(%{
      user_id: user_id,
      path: inspect(socket.view),
      method: "LIVEVIEW",
      params: %{},
      ip: get_remote_ip(socket)
    })
    |> Repo.insert()

    {:cont, socket}
  end

  defp get_user_id(conn) do
    cond do
      conn.assigns[:current_scope] && Map.has_key?(conn.assigns.current_scope.user, :id) ->
        conn.assigns.current_scope.user.id

      get_session(conn, :user_id) ->
        get_session(conn, :user_id)

      true ->
        nil
    end
  end

  defp log_operation(conn, user_id) do
    %OperationLog{}
    |> OperationLog.changeset(%{
      user_id: user_id,
      path: conn.request_path,
      method: conn.method,
      params: filter_params(conn.params),
      ip: get_ip(conn)
    })
    |> Repo.insert()
  end

  defp filter_params(params) when is_map(params) do
    params
    |> Map.drop(["_csrf_token", "password", "password_confirmation"])
    |> Enum.reduce(%{}, fn {k, v}, acc ->
      Map.put(acc, k, filter_params(v))
    end)
  end

  defp filter_params(params) when is_list(params) do
    Enum.map(params, &filter_params/1)
  end

  defp filter_params(other), do: other

  defp get_ip(conn) do
    case get_req_header(conn, "x-forwarded-for") do
      [ip | _] -> ip
      _ -> conn.remote_ip |> :inet_parse.ntoa() |> to_string()
    end
  end

  defp get_remote_ip(socket) do
    case socket.private[:connect_info] do
      %{peer_data: %{address: {a, b, c, d}}} -> "#{a}.#{b}.#{c}.#{d}"
      %{peer_data: %{address: {a, b, c, d, e, f, g, h}}} ->
        :inet.ntoa({a, b, c, d, e, f, g, h}) |> to_string()
      _ ->
        get_forwarded_ip(socket)
    end
  end

  defp get_forwarded_ip(socket) do
    case socket.private[:x_headers] do
      headers when is_list(headers) ->
        forwarded_headers = ["x-forwarded-for", "x-real-ip", "x-client-ip"]

        Enum.find_value(forwarded_headers, "unknown", fn header ->
          case List.keyfind(headers, header, 0) do
            {^header, value} ->
              String.split(value, ",") |> List.first() |> String.trim()
            nil -> nil
          end
        end)
      _ -> "unknown"
    end
  end

end
