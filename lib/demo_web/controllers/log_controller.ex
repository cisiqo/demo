defmodule DemoWeb.LogController do
  use DemoWeb, :controller
  import DemoWeb.Helper
  alias Demo.OperationLog

  require Logger

  def export_log(conn, %{"id" => id}) do
    logs = cond do
      id == "all" ->
        OperationLog.get_all()

      true ->
        ids = String.split(id, ",")
        OperationLog.get_by_ids(ids)
    end

    headers = ["ID", "Username", "Path", "Method", "Parameters", "IP", "Create Time", "Update Time"]
    rows = Enum.map(logs, fn log ->
      [
        log.id,
        log.user_id || "",
        log.path || "",
        log.method || "",
        log.params || "",
        log.ip || "",
        format_datetime(log.inserted_at),
        format_datetime(log.updated_at)
      ]
    end)

    data =
      [headers | rows]
        |> Enum.map(&csv_encode_row/1)
        |> Enum.join("\n")
        |> add_bom()

    conn
    |> put_resp_content_type("text/csv")
    |> put_resp_header("content-disposition", "attachment; filename=\"export.csv\"")
    |> send_resp(200, data)
  end

  def delete(conn, %{"id" => id}) do
    id = String.split(id, ",")
    Enum.each(id, fn x ->
      OperationLog.delete_log_by_id(x)
    end)

    conn
    |> put_flash(:info, "Delete successfully.")
    |> redirect(to: ~p"/system/logs")
  end

  defp csv_encode_row(row) do
    row
    |> Enum.map(&csv_encode_field/1)
    |> Enum.join(",")
  end

  defp csv_encode_field(field) when is_nil(field), do: ""
  defp csv_encode_field(field) do
    field_str = if is_map(field) do
      Jason.encode!(field)
    else
      to_string(field)
    end

    if String.contains?(field_str, [",", "\"", "\n", "\r"]) do
      escaped = String.replace(field_str, "\"", "\"\"")
      "\"#{escaped}\""
    else
      field_str
    end
  end

  defp add_bom(content) do
    <<0xEF, 0xBB, 0xBF>> <> content
  end
end
