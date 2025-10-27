defmodule DemoWeb.UserController do
  use DemoWeb, :controller
  import DemoWeb.Helper
  alias Demo.Management.Permission
  alias Demo.Accounts, as: User

  alias Demo.Role
  alias Demo.Permission

  require Logger

  def create_user(conn, %{"user" => params}) do
    name = Map.get(params, "name")
    email = Map.get(params, "email")
    password = Map.get(params, "password")

    if name == "" or email == "" or password == "" do
      conn
        |> put_flash(:error, "Invalid name, email or password")
        |> redirect(to: ~p"/system/user")
    else
      role_ids = Map.get(params, "roles")
      roles = if role_ids != nil do
        Role.get_by_ids(role_ids)
      else
        []
      end

      permission_ids = Map.get(params, "permissions")
      permissions = if permission_ids != nil do
        Permission.get_by_ids(permission_ids)
      else
        []
      end

      case User.create_user(roles, permissions, params) do
        {:error, _} ->
          conn
            |> put_flash(:error, "Name exist")
            |> redirect(to: ~p"/system/user")

        {:ok, _} ->
          conn
            |> redirect(to: ~p"/system/user")
      end
    end
  end

  def update_user(conn, %{"user" => params}) do
    id = Map.get(params, "id")
    username = Map.get(params, "username")
    email = Map.get(params, "email")

    if username == "" or email == "" do
      conn
        |> put_flash(:error, "Invalid name, email or password")
        |> redirect(to: ~p"/system/user")
    else
      role_ids = Map.get(params, "roles")
      roles = if role_ids != nil do
        Role.get_by_ids(role_ids)
      else
        []
      end

      permission_ids = Map.get(params, "permissions")
      permissions = if permission_ids != nil do
        Permission.get_by_ids(permission_ids)
      else
        []
      end

      user = User.get_user_role!(id)
      case User.update_user(user, roles, permissions, params) do
        {:error, _} ->
          conn
            |> put_flash(:error, "Name exist")
            |> redirect(to: ~p"/system/user")

        {:ok, _} ->
          conn
            |> redirect(to: ~p"/system/user")
      end
    end
  end

  def export_user(conn, %{"id" => id}) do
    users = cond do
      id == "all" ->
        User.get_all()

      true ->
        ids = String.split(id, ",")
        User.get_by_ids(ids)
    end

    headers = ["ID", "Username", "Email", "Create Time", "Update Time"]
    rows = Enum.map(users, fn user ->
      [
        user.id,
        user.name || "",
        user.email || "",
        format_datetime(user.inserted_at),
        format_datetime(user.updated_at)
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
      User.delete_user_by_id(x)
    end)

    conn
    |> put_flash(:info, "Delete successfully.")
    |> redirect(to: ~p"/system/user")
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
