defmodule DemoWeb.TableMenuComponents do
  use Phoenix.Component

  use DemoWeb, :verified_routes
  import DemoWeb.Helper

  attr :menus, :list, required: true
  attr :columns, :list, required: true
  attr :visible_columns, :list, required: true
  attr :drawer_checked, :boolean, default: false
  attr :expanded_ids, :list, default: []

  def menu_table(assigns) do
    ~H"""
    <table class="table border-b border-base-content/5 w-full">
      <thead>
        <tr>
          <%= for col <- @columns do %>
            <%= if col.key in @visible_columns do %>
              <th class={["text-left", col.width]}><%= col.label %></th>
            <% end %>
          <% end %>
          <th>Operation</th>
        </tr>
      </thead>
      <tbody>
        <%= for menu <- @menus do %>
          <.menu_row
            menu={menu}
            columns={@columns}
            visible_columns={@visible_columns}
            drawer_checked={@drawer_checked}
            expanded_ids={@expanded_ids}
            level={0} />
        <% end %>
      </tbody>
    </table>
    """
  end


  attr :menu, :map, required: true
  attr :columns, :list, required: true
  attr :visible_columns, :list, required: true
  attr :drawer_checked, :boolean, default: false
  attr :expanded_ids, :list, default: []
  attr :level, :integer, default: 0

  def menu_row(assigns) do
    assigns = assign(assigns, :expanded, assigns.menu.id in assigns.expanded_ids)

    ~H"""
    <tr>
      <%= for col <- @columns do %>
        <%= if col.key in @visible_columns and col.key in [:title, :icon, :uri] do %>
          <td>
            <div class="flex items-center">
              <%= cond do %>
              <% col.key == :title -> %>
                <%= if is_list(@menu.children) and length(@menu.children) > 0 do %>
                  <button
                    phx-click="toggle_menu"
                    phx-value-id={@menu.id}
                    class="mr-2 cursor-pointer">
                    <%= if @expanded, do: "▼", else: "▶" %>
                  </button>
                <% else %>
                  <span class="ml-6"></span>
                <% end %>
                <span style={"padding-left: #{@level * 20}px"}>
                  <%= Map.get(@menu, col.key) %>
                </span>
              <% col.key == :icon -> %>
                <span>
                  <Heroicons.icon :if={Map.get(@menu, col.key)} name={Map.get(@menu, col.key)} type="solid" class="h-5 w-5" />
                </span>
              <% true -> %>
                <span>
                  <%= if is_list(@menu.children) and length(@menu.children) > 0 do %>
                  <% else %>
                    <%= Map.get(@menu, col.key) %>
                  <% end %>
                </span>
              <% end %>
            </div>
          </td>
        <% end %>
      <% end %>

      <%= if :created_at in @visible_columns do %>
        <td><%= format_datetime(@menu.inserted_at) %></td>
      <% end %>
      <%= if :updated_at in @visible_columns do %>
        <td><%= format_datetime(@menu.updated_at) %></td>
      <% end %>

      <td>
        <div class="dropdown dropdown-end">
          <div tabindex="0" class="cursor-pointer">
            <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="size-5">
              <path stroke-linecap="round" stroke-linejoin="round" d="M12 6.75a.75.75 0 1 1 0-1.5.75.75 0 0 1 0 1.5ZM12 12.75a.75.75 0 1 1 0-1.5.75.75 0 0 1 0 1.5ZM12 18.75a.75.75 0 1 1 0-1.5.75.75 0 0 1 0 1.5Z" />
            </svg>
          </div>
          <ul tabindex="0"
              class={"dropdown-content menu bg-base-100 rounded-box w-28 p-2 shadow-sm #{if @drawer_checked, do: "hidden"}"}>
            <li><label phx-click="add" phx-value-id={@menu.id}>Add Child</label></li>
            <li><label phx-click="edit" phx-value-id={@menu.id}>Edit</label></li>
            <li><.link href={~p"/system/menu/#{@menu.id}"} method="delete">Delete</.link></li>
          </ul>
        </div>
      </td>
    </tr>

    <%= if @expanded do %>
      <%= for child <- @menu.children do %>
        <.menu_row
          menu={child}
          columns={@columns}
          visible_columns={@visible_columns}
          drawer_checked={@drawer_checked}
          expanded_ids={@expanded_ids}
          level={@level + 1} />
      <% end %>
    <% end %>
    """
  end
end
