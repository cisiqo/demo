defmodule DemoWeb.MenuController do
  use DemoWeb, :controller
  alias Demo.Menu
  alias Demo.Role

  require Logger

  def create_menu(conn, %{"menu" => params}) do
    title = Map.get(params, "title")

    if title == "" do
      conn
      |> put_flash(:error, "Invalid title")
      |> redirect(to: ~p"/system/menu")
    else
      role_ids = Map.get(params, "roles")

      roles =
        if role_ids != nil do
          Role.get_by_ids(role_ids)
        else
          []
        end

      case Menu.create_menu(roles, params) do
        {:error, _} ->
          conn
          |> put_flash(:error, "Title exist")
          |> redirect(to: ~p"/system/menu")

        {:ok, _} ->
          conn
          |> redirect(to: ~p"/system/menu")
      end
    end
  end

  def update_menu(conn, %{"menu" => params}) do
    id = Map.get(params, "id")
    title = Map.get(params, "title")

    if title == "" do
      conn
      |> put_flash(:error, "Invalid title")
      |> redirect(to: ~p"/system/menu")
    else
      role_ids = Map.get(params, "roles")

      roles =
        if role_ids != nil do
          Role.get_by_ids(role_ids)
        else
          []
        end

      menu = Menu.get_menu!(id)

      case Menu.update_menu(menu, roles, params) do
        {:error, _} ->
          conn
          |> put_flash(:error, "Title exist")
          |> redirect(to: ~p"/system/menu")

        {:ok, _} ->
          conn
          |> redirect(to: ~p"/system/menu")
      end
    end
  end

  def delete(conn, %{"id" => id}) do
    id = String.split(id, ",")

    Enum.each(id, fn x ->
      Menu.delete_menu_by_id(x)
    end)

    conn
    |> put_flash(:info, "Delete successfully.")
    |> redirect(to: ~p"/system/menu")
  end
end
