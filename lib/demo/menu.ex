defmodule Demo.Menu do
  import Ecto.Query, warn: false
  alias Demo.Repo
  alias Demo.Management.Menu

  require Logger

  @default_page_size 10
  @max_page_size 100

  def create_menu(roles, attrs) do
    %Menu{}
      |> Menu.changeset(attrs)
      |> Menu.update_role(roles)
      |> Repo.insert()
  end

  def get_menu!(id) do
    Repo.get!(Menu, id)
      |> Repo.preload(:roles)
  end

  def get_menu_role!(id) do
    Repo.get!(Menu, id)
      |> Repo.preload(:roles)
      |> Repo.preload(:permission)
      |> Repo.preload(:parent)
  end

  def delete_menu_by_id(id) do
    Repo.delete_all(from(Menu, where: [id: ^id]))
    :ok
  end

  def update_menu(menu, roles, attrs) do
    menu
      |> Menu.changeset(attrs)
      |> Menu.update_role(roles)
      |> Repo.update()
  end

  def parent_node(id \\ nil) do
    if id do
      children_query =
        from c in Menu,
        where: c.id != type(^id, :integer)

      base = from u in Menu,
        where: is_nil(u.parent_id) and u.id != type(^id, :integer),
        order_by: [asc: :order]

      Repo.all(base) |> Repo.preload(children: children_query)
    else
      base = from u in Menu,
        where: is_nil(u.parent_id),
        order_by: [asc: :order]

      Repo.all(base) |> Repo.preload(:children)
    end
  end

  def all_menus() do
    base =
      from u in Menu,
        where: is_nil(u.parent_id),
        order_by: [desc: :id]

    Repo.all(base) |> Repo.preload(:children)
  end

  def list_menus(opts \\ []) when is_list(opts) do
    page = opts |> Keyword.get(:page, 1) |> normalize_page()
    page_size =
      opts
        |> Keyword.get(:page_size, @default_page_size)
        |> clamp(1, @max_page_size)

    q = Keyword.get(opts, :q, "")

    base =
      from u in Menu,
        where: is_nil(u.parent_id),
        where: ^search_dynamic(q)

    all_rows = Repo.all(base)

    order = [desc: :id]
    query =
      base
      |> order_by(^order)
      |> limit(^ (page_size))
      |> offset(^ ((page - 1) * page_size))

    current_rows = Repo.all(query) |> Repo.preload(:children)

    {current_rows, length(all_rows)}
  end

  defp search_dynamic(q) when q in [nil, ""], do: true
  defp search_dynamic(q) do
    pat = "%#{q}%"
    dynamic([u], ilike(u.title, ^pat) or ilike(u.uri, ^pat))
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

end
