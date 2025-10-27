defmodule DemoWeb.RoleController do
  use DemoWeb, :controller
  import DemoWeb.Helper
  alias Demo.Role
  alias Demo.Permission

  require Logger

  def create_role(conn, %{"role" => params}) do
    name = Map.get(params, "name")
    slug = Map.get(params, "slug")

    if name == "" or slug == "" do
      conn
        |> put_flash(:error, "Invalid name or slug")
        |> redirect(to: ~p"/system/role")
    else
      permission_ids = Map.get(params, "permissions")
      permissions = if permission_ids != nil do
        Permission.get_by_ids(permission_ids)
      else
        []
      end

      case Role.create_role(permissions, params) do
        {:error, _} ->
          conn
            |> put_flash(:error, "Name exist")
            |> redirect(to: ~p"/system/role")

        {:ok, _} ->
          conn
            |> redirect(to: ~p"/system/role")
      end
    end
  end

  def update_role(conn, %{"role" => params}) do
    id = Map.get(params, "id")
    name = Map.get(params, "name")
    slug = Map.get(params, "slug")

    role = Role.get_role!(id)

    if name == "" or slug == "" do
      conn
        |> put_flash(:error, "Invalid name or slug")
        |> redirect(to: ~p"/system/role")
    else
      permission_ids = Map.get(params, "permissions")
      permissions = if permission_ids != nil do
        Permission.get_by_ids(permission_ids)
      else
        []
      end

      case Role.update_role(role, permissions, params) do
        {:error, _} ->
          conn
            |> put_flash(:error, "Name exist")
            |> redirect(to: ~p"/system/role")

        {:ok, _} ->
          conn
            |> redirect(to: ~p"/system/role")
      end
    end
  end

  def export_role(conn, %{"id" => id}) do
    roles = cond do
      id == "all" ->
        Role.get_all()

      true ->
        ids = String.split(id, ",")
        Role.get_by_ids(ids)
    end

    headers = ["ID", "Slug", "Name", "Create Time", "Update Time"]
    rows = Enum.map(roles, fn role ->
      [
        role.id,
        role.slug || "",
        role.name || "",
        format_datetime(role.inserted_at),
        format_datetime(role.updated_at)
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
      Role.delete_role_by_id(x)
    end)

    conn
    |> put_flash(:info, "Delete successfully.")
    |> redirect(to: ~p"/system/role")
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
