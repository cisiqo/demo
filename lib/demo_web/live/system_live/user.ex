defmodule DemoWeb.SystemLive.User do
  use DemoWeb, :live_view
  on_mount {DemoWeb.Plugs.OperationLogger, :log}

  alias Demo.Role
  alias Demo.Permission
  alias Demo.Accounts
  alias Demo.Accounts.User

  require Logger

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.main flash={@flash} current_scope={@current_scope}>
      <div class="flex flex-col h-[calc(100vh-80px)]">
        <div class="shrink-0">
          <div class="flex flex-row justify-between mb-4 items-center">
            <div class="flex items-center">
              <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="size-6">
                <path stroke-linecap="round" stroke-linejoin="round" d="M3.75 6.75h16.5M3.75 12h16.5m-16.5 5.25h16.5" />
              </svg>
              <span class="text-xl ml-2">User List</span>
            </div>
          </div>
          <div class="bg-white">
            <div class="flex flex-row justify-between p-4 items-center">
              <div class="join">
                <div class={"btn w-27 items-center join-item #{if(length(@selected_ids) == 0, do: "hidden")}"}>
                  Selected {length(@selected_ids)}
                </div>
                <div class={"dropdown dropdown-end join-item mr-2 #{if(length(@selected_ids) == 0, do: "hidden")}"}>
                  <div tabindex="0" role="button" class="btn pl-1 pr-1">
                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="size-4">
                      <path stroke-linecap="round" stroke-linejoin="round" d="m19.5 8.25-7.5 7.5-7.5-7.5" />
                    </svg>
                  </div>
                  <ul tabindex="0" class="dropdown-content menu bg-base-100 rounded-box z-1 w-28 p-2 shadow-sm">
                    <li><.link href={~p"/system/user/#{Enum.join(@selected_ids, ",")}"} method="delete">Delete</.link></li>
                  </ul>
                </div>

                <button  class="btn rounded-sm btn-primary" phx-click={JS.toggle(to: "#item")}>
                  <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="size-4">
                    <path stroke-linecap="round" stroke-linejoin="round" d="M12 3c2.755 0 5.455.232 8.083.678.533.09.917.556.917 1.096v1.044a2.25 2.25 0 0 1-.659 1.591l-5.432 5.432a2.25 2.25 0 0 0-.659 1.591v2.927a2.25 2.25 0 0 1-1.244 2.013L9.75 21v-6.568a2.25 2.25 0 0 0-.659-1.591L3.659 7.409A2.25 2.25 0 0 1 3 5.818V4.774c0-.54.384-1.006.917-1.096A48.32 48.32 0 0 1 12 3Z" />
                  </svg>
                  Select
                </button>
              </div>
              <div class="flex">
                <div class="flex">
                  <div class="drawer drawer-end mr-2">
                    <!-- Drawer toggle -->
                    <input id="my-drawer-4" type="checkbox" class="drawer-toggle" checked={@drawer_checked} />

                    <!-- Page content -->
                    <div class="drawer-content">
                      <label for="my-drawer-4" class="drawer-button btn btn-primary">
                        <svg xmlns="http://www.w3.org/2000/svg" fill="none"
                          viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor"
                          class="size-4">
                          <path stroke-linecap="round" stroke-linejoin="round" d="M12 4.5v15m7.5-7.5h-15" />
                        </svg>
                        Add
                      </label>
                    </div>

                    <!-- Drawer side -->
                    <div class="drawer-side">
                      <label for="my-drawer-4" aria-label="close sidebar" class="drawer-overlay" phx-click="close_drawer"></label>

                      <div class="bg-base-200 text-base-content min-h-full w-96 p-6 flex flex-col">
                        <!-- Header -->
                        <div class="flex justify-between items-center">
                          <h2 class="text-lg font-semibold">{if @drawer_checked, do: "Update", else: "Create"}</h2>
                          <label for="my-drawer-4" class="btn btn-sm btn-circle btn-ghost" phx-click="close_drawer">✕</label>
                        </div>
                        <div class="divider"></div>

                        <.form for={@create_form}
                          id="create-user-form"
                          action={~p"/system/user"}
                          class="flex flex-col space-y-4 flex-1">

                          <input type="hidden" name="user[id]" value={if(@create_form[:id].value != nil, do: @create_form[:id].value)} />

                          <div class="form-control">
                            <label class="input w-64">
                              Username
                              <input type="text" class="grow" name="user[name]" value={@create_form[:name].value} placeholder="Username" />
                            </label>
                          </div>

                          <div class="form-control">
                            <label class="input w-64">
                              Email
                              <input type="text" class="grow" name="user[email]" value={@create_form[:email].value} placeholder="Email" />
                            </label>
                          </div>

                          <div class="form-control">
                            <label class="input w-80">
                              Password
                              <input type="password" class="grow" name="user[password]" placeholder="Password" />
                            </label>
                          </div>

                          <div class="form-control">
                            <label class="input w-80">
                              Confirm Password
                              <input type="password" class="grow" name="user[password_confirmation]" placeholder="Confirm Password" />
                            </label>
                          </div>

                          <div class="form-control">
                            <.live_component
                              module={DemoWeb.MultiSelect}
                              id="user-form-role-multi-select"
                              placeholder="Role"
                              name="user[roles][]"
                              options={@roles}
                              selected={@create_form[:roles].value}
                              multiple={true}
                            />
                          </div>

                          <div class="form-control">
                            <.live_component
                                module={DemoWeb.MultiSelect}
                                id="user-form-permission-multi-select"
                                placeholder="Permission"
                                name="user[permissions][]"
                                options={@permissions}
                                selected={@create_form[:permissions].value}
                                multiple={true}
                              />
                          </div>

                          <div class="mt-auto">
                            <div class="divider"></div>
                            <div class="flex flex-row-reverse">
                              <button type="submit" class="btn btn-primary">Submit</button>
                              <label for="my-drawer-4" class="btn mr-2"
                                    onclick="document.getElementById('create-user-form').reset()">Cancel</label>
                            </div>
                          </div>
                        </.form>
                      </div>
                    </div>
                  </div>
                </div>

                <div class="join">
                  <.link href={~p"/system/user/export/all"}  method="post" target="_blank" class="btn join-item">
                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="size-4">
                      <path stroke-linecap="round" stroke-linejoin="round" d="M3 16.5v2.25A2.25 2.25 0 0 0 5.25 21h13.5A2.25 2.25 0 0 0 21 18.75V16.5M16.5 12 12 16.5m0 0L7.5 12m4.5 4.5V3" />
                    </svg>
                    Export
                  </.link>
                  <div class="dropdown dropdown-end join-item mr-2">
                    <div tabindex="0" role="button" class="btn pl-1 pr-1">
                      <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="size-4">
                        <path stroke-linecap="round" stroke-linejoin="round" d="m19.5 8.25-7.5 7.5-7.5-7.5" />
                      </svg>
                    </div>
                     <ul tabindex="0" class="dropdown-content menu bg-base-100 rounded-box z-1 w-32 p-2 shadow-sm">
                      <li><.link href={~p"/system/user/export/all"} method="post" target="_blank">All</.link></li>
                      <li><.link href={~p"/system/user/export/#{Enum.map(@users, & &1.id) |> Enum.join(",")}"} method="post" target="_blank">Current Page</.link></li>
                      <%= if @selected_ids != [] do %>
                        <li><.link href={~p"/system/user/export/#{Enum.join(@selected_ids, ",")}"} method="post" target="_blank">Selected Row</.link></li>
                      <% else %>
                        <li><a>Selected Row</a></li>
                      <% end %>
                    </ul>
                  </div>
                  <div class="dropdown dropdown-end">
                    <div tabindex="0" role="button" class="btn">
                      <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="size-6">
                        <path stroke-linecap="round" stroke-linejoin="round" d="M3.375 19.5h17.25m-17.25 0a1.125 1.125 0 0 1-1.125-1.125M3.375 19.5h7.5c.621 0 1.125-.504 1.125-1.125m-9.75 0V5.625m0 12.75v-1.5c0-.621.504-1.125 1.125-1.125m18.375 2.625V5.625m0 12.75c0 .621-.504 1.125-1.125 1.125m1.125-1.125v-1.5c0-.621-.504-1.125-1.125-1.125m0 3.75h-7.5A1.125 1.125 0 0 1 12 18.375m9.75-12.75c0-.621-.504-1.125-1.125-1.125H3.375c-.621 0-1.125.504-1.125 1.125m19.5 0v1.5c0 .621-.504 1.125-1.125 1.125M2.25 5.625v1.5c0 .621.504 1.125 1.125 1.125m0 0h17.25m-17.25 0h7.5c.621 0 1.125.504 1.125 1.125M3.375 8.25c-.621 0-1.125.504-1.125 1.125v1.5c0 .621.504 1.125 1.125 1.125m17.25-3.75h-7.5c-.621 0-1.125.504-1.125 1.125m8.625-1.125c.621 0 1.125.504 1.125 1.125v1.5c0 .621-.504 1.125-1.125 1.125m-17.25 0h7.5m-7.5 0c-.621 0-1.125.504-1.125 1.125v1.5c0 .621.504 1.125 1.125 1.125M12 10.875v-1.5m0 1.5c0 .621-.504 1.125-1.125 1.125M12 10.875c0 .621.504 1.125 1.125 1.125m-2.25 0c.621 0 1.125.504 1.125 1.125M13.125 12h7.5m-7.5 0c-.621 0-1.125.504-1.125 1.125M20.625 12c.621 0 1.125.504 1.125 1.125v1.5c0 .621-.504 1.125-1.125 1.125m-17.25 0h7.5M12 14.625v-1.5m0 1.5c0 .621-.504 1.125-1.125 1.125M12 14.625c0 .621.504 1.125 1.125 1.125m-2.25 0c.621 0 1.125.504 1.125 1.125m0 1.5v-1.5m0 0c0-.621.504-1.125 1.125-1.125m0 0h7.5" />
                      </svg>
                      <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="size-4">
                        <path stroke-linecap="round" stroke-linejoin="round" d="m19.5 8.25-7.5 7.5-7.5-7.5" />
                      </svg>
                    </div>
                    <ul tabindex="0" class="dropdown-content menu bg-base-100 rounded-box z-1 w-40 shadow-sm">
                      <li><a><input type="checkbox" class="checkbox" phx-click="field_checkbox_all" checked={@visible_all_field} />All</a></li>
                      <div class="mt-1 mb-1 border border-zinc-300"></div>
                      <%= for col <- @columns do %>
                        <li>
                          <a>
                            <input type="checkbox"
                              class="checkbox"
                              phx-click="field_checkbox"
                              phx-value-column={col.key}
                              checked={col.key in @visible_columns}/>
                            <%= col.label %>
                          </a>
                        </li>
                      <% end %>
                    </ul>
                  </div>
                </div>
              </div>
            </div>
            <div id="item" class="mb-4 ml-4 pb-4 hidden">
              <.form for={@form} id="search" phx-submit="search">
                <ul class="flex flex-row space-x-4 items-center">
                  <li>
                    <label class="input w-64">
                      <input type="text" class="grow" field={@form[:q]} name="q" value={@q} placeholder="Input Please" phx-change="search" />
                    </label>
                  </li>
                  <li>
                    <button type="reset" class="btn btn-primary" phx-click={JS.push("reset_search")}>Reset</button>
                  </li>
                </ul>
              </.form>
            </div>
          </div>
        </div>

        <div id="table" class="flex-grow overflow-auto bg-white border border-base-content/5 min-h-0">
          <table class="table border-b border-base-content/5">
            <thead>
              <tr>
                <th class="w-20">
                  <input
                    type="checkbox"
                    class="checkbox"
                    phx-click="toggle_all"
                    checked={@all_selected}/>
                </th>
                <%= for col <- @columns do %>
                  <%= if col.key in @visible_columns do %>
                    <th class={if(col.width != nil, do: col.width)}>{col.label}</th>
                  <% end %>
                <% end %>
                <th>Operation</th>
              </tr>
            </thead>
            <tbody>
              <%= for user <- @users do %>
                <tr>
                  <td>
                    <input
                      type="checkbox"
                      class="checkbox"
                      value={user.id}
                      phx-click="toggle_one"
                      phx-value-id={user.id}
                      checked={user.id in @selected_ids} />
                  </td>
                  <%= for col <- @columns do %>
                    <%= if col.key in @visible_columns and col.key in [:id, :email, :name] do %>
                      <td><%= Map.get(user, col.key) %></td>
                    <% end %>
                  <% end %>
                  <%= if :created_at in @visible_columns do %>
                    <td><%= format_datetime(user.inserted_at) %></td>
                  <% end %>
                  <%= if :updated_at in @visible_columns do %>
                    <td><%= format_datetime(user.updated_at) %></td>
                  <% end %>
                  <td>
                    <div class="dropdown dropdown-end">
                      <div tabindex="0" class="cursor-pointer">
                        <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="size-5">
                          <path stroke-linecap="round" stroke-linejoin="round" d="M12 6.75a.75.75 0 1 1 0-1.5.75.75 0 0 1 0 1.5ZM12 12.75a.75.75 0 1 1 0-1.5.75.75 0 0 1 0 1.5ZM12 18.75a.75.75 0 1 1 0-1.5.75.75 0 0 1 0 1.5Z" />
                        </svg>
                      </div>
                      <ul tabindex="0" class={"dropdown-content menu bg-base-100 rounded-box w-17 p-2 shadow-sm #{if @drawer_checked, do: "hidden"}"}>
                        <li><label phx-click="edit" phx-value-id={user.id}>Edit</label></li>
                        <%= if assigns.current_scope.user.id != user.id do %>
                          <li><.link href={~p"/system/user/#{user.id}"} method="delete">Delete</.link></li>
                        <% end %>
                      </ul>
                    </div>
                  </td>
                </tr>
              <% end %>
            </tbody>
          </table>
        </div>

        <div class="shrink-0">
          <.live_component
            module={DemoWeb.Pagination}
            id="users-pagination"
            page={@page}
            page_size={@page_size}
            total={@total}
          />
        </div>
      </div>
    </Layouts.main>

    <script>
      document.addEventListener('DOMContentLoaded', function () {
        const toggle = document.getElementById('my-drawer-4');
        const form = document.getElementById('create-user-form');

        if (toggle && form) {
          toggle.addEventListener('change', function (e) {
            if (e.target.checked) {
              form.reset();

              form.querySelectorAll('select').forEach(sel => {
                const placeholderIndex = Array.from(sel.options)
                  .findIndex(o => o.disabled && o.defaultSelected);
                sel.selectedIndex = placeholderIndex >= 0 ? placeholderIndex : 0;
              });
            }
          });
        }
      });
    </script>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    columns = [
      %{key: :id, label: "ID", width: "w-20"},
      %{key: :name, label: "Username", width: "w-40"},
      %{key: :email, label: "Email", width: nil},
      %{key: :created_at, label: "Create Time", width: "w-60"},
      %{key: :updated_at, label: "Update Time", width: "w-60"}
    ]
    {:ok,
      socket
      |> assign(:page_title, "User Management")
      |> assign(:users, [])
      |> assign(:q, "")
      |> assign(:form, nil)
      |> assign(:columns, columns)
      |> assign(:drawer_checked, false)
      |> assign(:visible_columns, Enum.map(columns, & &1.key))
      |> assign(:selected_ids, [])
      |> assign(:all_selected, false)
      |> assign(:visible_all_field, true)}
  end

  @impl true
  def handle_params(params, _uri, socket) do
    form_data = %{"name" => nil, "email" => nil, "roles" => [], "permissions" => []}
    page_size = 10
    page      = Map.get(params, "page", 1)
    q         = Map.get(params, "q", "")

    {users, total} =
      Accounts.list_users(
        page: page,
        q: q
      )

    roles = Role.get_all()
    permissions = Permission.get_all()

    {:noreply,
    socket
    |> assign(:page_title, "User Management")
    |> assign(:users, users)
    |> assign(:roles, roles)
    |> assign(:permissions, permissions)
    |> assign(:total, total)
    |> assign(:page, page)
    |> assign(:page_size, page_size)
    |> assign(:q, q)
    |> assign(:drawer_checked, false)
    |> assign(:create_form, to_form(form_data))}
  end

  @impl true
  def handle_event("edit", %{"id" => id}, socket) do
    user = Accounts.get_user_role!(id)
    form_data = User.changeset(user, %{})

    {:noreply,
    socket
    |> assign(:create_form, to_form(form_data))
    |> assign(:drawer_checked, true)}
  end

  @impl true
  def handle_event("close_drawer", _params, socket) do
    form_data = %{"name" => nil, "email" => nil, "roles" => [], "permissions" => []}
    send_update(DemoWeb.MultiSelect, id: "user-form-role-multi-select", reload: true)
    send_update(DemoWeb.MultiSelect, id: "user-form-permission-multi-select", reload: true)
    {:noreply,
      socket
      |> assign(:create_form, to_form(form_data))
      |> assign(:drawer_checked, false)}
  end

  @impl true
  def handle_event("search", %{"q" => q}, socket) do
    page = socket.assigns.page
    page_size = socket.assigns.page_size
    {users, total} =
      Accounts.list_users(
        q: q,
        page: page,
        page_size: page_size
      )

    {:noreply,
    socket
    |> assign(:users, users)
    |> assign(:total, total)
    |> assign(:q, q)}
  end

  @impl true
  def handle_event("reset_search", _params, socket) do
    page_size = 10
    page      = 1
    q         = ""
    {users, total} =
      Accounts.list_users(
        q: q
      )

    {:noreply,
    socket
    |> assign(:users, users)
    |> assign(:total, total)
    |> assign(:q, q)
    |> assign(:page, page)
    |> assign(:page_size, page_size)}
  end

  @impl true
  def handle_event("toggle_all", _, socket) do
    if socket.assigns.all_selected do
      {:noreply, assign(socket, selected_ids: [], all_selected: false)}
    else
      ids = Enum.map(socket.assigns.users, & &1.id)
      {:noreply, assign(socket, selected_ids: ids, all_selected: true)}
    end
  end

  @impl true
  def handle_event("toggle_one", %{"id" => id}, socket) do
    id = String.to_integer(id)

    selected =
      if id in socket.assigns.selected_ids do
        socket.assigns.selected_ids -- [id]
      else
        [id | socket.assigns.selected_ids]
      end

    {:noreply,
    socket
    |> assign(:selected_ids, selected)
    |> assign(:all_selected, length(selected) == length(socket.assigns.users))}
  end

  @impl true
  def handle_event("field_checkbox", %{"column" => column}, socket) do
    column_atom = String.to_existing_atom(column)

    visible =
      if column_atom in socket.assigns.visible_columns do
        socket.assigns.visible_columns -- [column_atom]
      else
        [column_atom | socket.assigns.visible_columns]
      end

    {:noreply,
     socket
     |> assign(:visible_columns, visible)
     |> assign(:visible_all_field, length(visible) == length(socket.assigns.columns))}
  end

  @impl true
  def handle_event("field_checkbox_all", _params, socket) do
    if socket.assigns.visible_all_field do
      {:noreply, assign(socket, visible_columns: [], visible_all_field: false)}
    else
      {:noreply,
       assign(socket,
         visible_columns: Enum.map(socket.assigns.columns, & &1.key),
         visible_all_field: true
       )}
    end
  end

  @impl true
  def handle_info({:paginate, paginate}, socket) do
    q = socket.assigns.q
    page  = Map.get(paginate, :page, 1)
    page_size  = Map.get(paginate, :page_size, 20)

    {users, total} =
      Accounts.list_users(
        q: q,
        page: page,
        page_size: page_size
      )

    {:noreply,
    socket
    |> assign(:users, users)
    |> assign(:page, page)
    |> assign(:page_size, page_size)
    |> assign(:total, total)}
  end

end
