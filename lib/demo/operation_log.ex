defmodule Demo.OperationLog do
  import Ecto.Query, warn: false
  alias Demo.Repo
  alias Demo.Management.OperationLog

  @default_page_size 10
  @max_page_size 100

  require Logger

  def delete_log_by_id(id) do
    Repo.delete_all(from(OperationLog, where: [id: ^id]))
    :ok
  end

  def get_all() do
    base =
      from u in OperationLog

    Repo.all(base)
  end

  def get_by_ids(ids) do
    base =
      from u in OperationLog,
        where: ^dynamic([u], u.id in ^ids)

    Repo.all(base)
  end

  def list_logs(opts \\ []) when is_list(opts) do
    page = opts |> Keyword.get(:page, 1) |> normalize_page()
    page_size =
      opts
        |> Keyword.get(:page_size, @default_page_size)
        |> clamp(1, @max_page_size)

    q = Keyword.get(opts, :q, "")

    base =
      from u in OperationLog,
        preload: [:user],
        where: ^search_dynamic(q)

    all_rows = Repo.all(base)

    order = [desc: :id]
    query =
      base
      |> order_by(^order)
      |> limit(^ (page_size))
      |> offset(^ ((page - 1) * page_size))
    current_rows = Repo.all(query)

    {current_rows, length(all_rows)}
  end

  defp search_dynamic(q) when q in [nil, ""], do: true
  defp search_dynamic(q) do
    pat = "%#{q}%"
    dynamic([u], ilike(u.path, ^pat) or ilike(u.method, ^pat))
  end

  defp normalize_page(n) when is_integer(n) and n > 0, do: n
  defp normalize_page(n) when is_binary(n) do
    case Integer.parse(n) do
      {i, _} when i > 0 -> i
      _ -> 1
    end
  end
  defp normalize_page(_), do: 1

  defp clamp(n, min, max) when is_integer(n), do: n |> max(min) |> min(max)
  defp clamp(n, min, max) when is_binary(n) do
    case Integer.parse(n) do
      {i, _} -> clamp(i, min, max)
      _ -> min
    end
  end

  def log(data) do
    Task.Supervisor.start_child(Demo.LogTaskSupervisor, fn ->
      %OperationLog{}
      |> OperationLog.changeset(data)
      |> Repo.insert()
    end)
  end

  def get_ip_from_conn(conn) do
    case Plug.Conn.get_req_header(conn, "x-forwarded-for") do
      [ip | _] -> ip
      _ -> conn.remote_ip |> :inet_parse.ntoa() |> to_string()
    end
  end

end
