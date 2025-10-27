defmodule DemoWeb.PermissionController do
  use DemoWeb, :controller
  import DemoWeb.Helper
  alias Demo.Permission

  require Logger

  def create_permission(conn, %{"permission" => params}) do
    name = Map.get(params, "name")
    http_method = Map.get(params, "http_method")
    slug = Map.get(params, "slug")

    if name == "" or slug == "" do
      conn
        |> put_flash(:error, "Invalid name or slug")
        |> redirect(to: ~p"/system/permission")
    else
      params = if http_method != [] and http_method != nil do
        Map.replace(params, "http_method", Enum.join(http_method, ","))
      else
        params
      end

      case Permission.create_permission(params) do
        {:error, _} ->
          conn
            |> put_flash(:error, "Name exist")
            |> redirect(to: ~p"/system/permission")

        {:ok, _} ->
          conn
            |> redirect(to: ~p"/system/permission")
      end
    end
  end

  def update_permission(conn, %{"permission" => params}) do
    id = Map.get(params, "id")
    name = Map.get(params, "name")
    slug = Map.get(params, "slug")
    http_method = Map.get(params, "http_method")

    permission = Permission.get_permission!(id)

    if name == "" or slug == "" do
      conn
        |> put_flash(:error, "Invalid name or slug")
        |> redirect(to: ~p"/system/permission")
    else
      params = if http_method != [] and http_method != nil do
        Map.replace(params, "http_method", Enum.join(http_method, ","))
      else
        params
      end

      case Permission.update_permission(permission, params) do
        {:error, _} ->
          conn
            |> put_flash(:error, "Name exist")
            |> redirect(to: ~p"/system/permission")

        {:ok, _} ->
          conn
            |> redirect(to: ~p"/system/permission")
      end
    end
  end

  def export_permission(conn, %{"id" => id}) do
    permissions = cond do
      id == "all" ->
        Permission.get_all()

      true ->
        ids = String.split(id, ",")
        Permission.get_by_ids(ids)
    end

    headers = ["ID", "Slug", "Name", "Http Method", "Http Path", "Create Time", "Update Time"]
    rows = Enum.map(permissions, fn permission ->
      [
        permission.id,
        permission.slug || "",
        permission.name || "",
        permission.http_method || "",
        permission.http_path || "",
        format_datetime(permission.inserted_at),
        format_datetime(permission.updated_at)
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
      Permission.delete_permission_by_id(x)
    end)

    conn
    |> put_flash(:info, "Delete successfully.")
    |> redirect(to: ~p"/system/permission")
  end

  defp csv_encode_row(row) do
    row
    |> Enum.map(&csv_encode_field/1)
    |> Enum.join(",")
  end

  defp csv_encode_field(field) when is_nil(field), do: ""
  defp csv_encode_field(field) do
    field_str = to_string(field)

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
