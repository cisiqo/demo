defmodule DemoWeb.SystemLive.Menu do
  use DemoWeb, :live_view
  on_mount {DemoWeb.Plugs.OperationLogger, :log}

  alias Demo.Role
  alias Demo.Permission
  alias Demo.Menu
  alias Demo.Management.Menu, as: EctoMenu

  import DemoWeb.TableMenuComponents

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
              <span class="text-xl ml-2">Menu List</span>
            </div>
          </div>
          <div class="bg-white">
            <div class="flex flex-row-reverse justify-between p-4 items-center">

              <div class="flex">
                <div class="drawer drawer-end">
                  <!-- Drawer toggle -->
                  <input id="my-drawer-4" type="checkbox" class="drawer-toggle" checked={@drawer_checked} />

                  <!-- Page content -->
                  <div class="drawer-content">
                    <label for="my-drawer-4" id="drawer-button" class="drawer-button btn btn-primary mr-2">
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
                      <div class="flex justify-between items-center">
                        <h2 class="text-lg font-semibold">{if @drawer_checked, do: "Update", else: "Create"}</h2>
                        <label for="my-drawer-4" class="btn btn-sm btn-circle btn-ghost" phx-click="close_drawer">✕</label>
                      </div>
                      <div class="divider"></div>

                      <.form for={@create_form} id="create-menu-form"
                        class="flex flex-col space-y-4 flex-1"
                        action={~p"/system/menu"}
                        phx-submit="create"
                        phx-trigger-action={@trigger_submit}>

                        <input type="hidden" name="menu[id]" value={if(@create_form[:id].value != nil, do: @create_form[:id].value)} />

                        <div class="form-control">
                          <label class="input w-64">
                            <span class="w-20">
                              Parent
                            </span>
                            <.live_component
                              module={DemoWeb.TreeSelect}
                              id="tree-select"
                              name="menu[parent_id]"
                              options={@parent_node}
                              selected={if(@create_form[:parent].value != nil, do: [@create_form[:parent].value], else: [])}
                            />
                          </label>
                        </div>

                        <div class="form-control">
                          <label class="input w-64">
                            Title
                            <input type="text" class="grow" name="menu[title]" value={@create_form[:title].value} placeholder="Title" />
                          </label>
                        </div>

                        <div class="form-control">
                          <label class="input w-64">
                            Icon
                            <.live_component
                              module={DemoWeb.IconPicker}
                              id="menu-icon-picker"
                              field="menu[icon]"
                              value={@create_form[:icon].value} />
                           </label>
                        </div>


                        <div class="form-control">
                          <label class="input w-64">
                            Router
                            <input type="text" class="grow" name="menu[uri]" value={@create_form[:uri].value} placeholder="Router" />
                          </label>
                        </div>

                        <.live_component
                            module={DemoWeb.MultiSelect}
                            id="form-role-multi-select"
                            placeholder="Role"
                            name="menu[roles][]"
                            options={@roles}
                            selected={@create_form[:roles].value}
                            multiple={true}
                          />

                        <div class="form-control">
                          <.live_component
                              module={DemoWeb.MultiSelect}
                              id="form-permission-multi-select"
                              placeholder="Permission"
                              name="menu[permission_id]"
                              options={@permissions}
                              selected={if(@create_form[:permission].value != nil, do: [@create_form[:permission].value], else: [])}
                              multiple={false}
                            />
                        </div>

                        <div class="mt-auto">
                          <div class="divider"></div>
                          <div class="flex flex-row-reverse">
                            <button type="submit" class="btn btn-primary">Submit</button>
                            <label for="my-drawer-4" class="btn mr-2" phx-click="close_drawer">Cancel</label>
                          </div>
                        </div>
                      </.form>
                    </div>
                  </div>
                </div>

                <div class="dropdown dropdown-end">
                  <div tabindex="0" role="button" class="btn rounded-sm">
                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="size-6">
                      <path stroke-linecap="round" stroke-linejoin="round" d="M3.375 19.5h17.25m-17.25 0a1.125 1.125 0 0 1-1.125-1.125M3.375 19.5h7.5c.621 0 1.125-.504 1.125-1.125m-9.75 0V5.625m0 12.75v-1.5c0-.621.504-1.125 1.125-1.125m18.375 2.625V5.625m0 12.75c0 .621-.504 1.125-1.125 1.125m1.125-1.125v-1.5c0-.621-.504-1.125-1.125-1.125m0 3.75h-7.5A1.125 1.125 0 0 1 12 18.375m9.75-12.75c0-.621-.504-1.125-1.125-1.125H3.375c-.621 0-1.125.504-1.125 1.125m19.5 0v1.5c0 .621-.504 1.125-1.125 1.125M2.25 5.625v1.5c0 .621.504 1.125 1.125 1.125m0 0h17.25m-17.25 0h7.5c.621 0 1.125.504 1.125 1.125M3.375 8.25c-.621 0-1.125.504-1.125 1.125v1.5c0 .621.504 1.125 1.125 1.125m17.25-3.75h-7.5c-.621 0-1.125.504-1.125 1.125m8.625-1.125c.621 0 1.125.504 1.125 1.125v1.5c0 .621-.504 1.125-1.125 1.125m-17.25 0h7.5m-7.5 0c-.621 0-1.125.504-1.125 1.125v1.5c0 .621.504 1.125 1.125 1.125M12 10.875v-1.5m0 1.5c0 .621-.504 1.125-1.125 1.125M12 10.875c0 .621.504 1.125 1.125 1.125m-2.25 0c.621 0 1.125.504 1.125 1.125M13.125 12h7.5m-7.5 0c-.621 0-1.125.504-1.125 1.125M20.625 12c.621 0 1.125.504 1.125 1.125v1.5c0 .621-.504 1.125-1.125 1.125m-17.25 0h7.5M12 14.625v-1.5m0 1.5c0 .621-.504 1.125-1.125 1.125M12 14.625c0 .621.504 1.125 1.125 1.125m-2.25 0c.621 0 1.125.504 1.125 1.125m0 1.5v-1.5m0 0c0-.621.504-1.125 1.125-1.125m0 0h7.5" />
                    </svg>
                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="size-4">
                      <path stroke-linecap="round" stroke-linejoin="round" d="m19.5 8.25-7.5 7.5-7.5-7.5" />
                    </svg>
                  </div>
                  <ul tabindex="0" class="dropdown-content menu bg-base-100 rounded-box z-1 w-38 shadow-sm">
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
        </div>

        <div id="table" class="flex-grow overflow-auto bg-white border border-base-content/5 min-h-0">
          <.menu_table
              menus={@menus}
              columns={@columns}
              visible_columns={@visible_columns}
              drawer_checked={@drawer_checked}
              expanded_ids={@expanded_ids} />
        </div>

        <div class="shrink-0">
          <.live_component
            module={DemoWeb.Pagination}
            id="menus-pagination"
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
        const form = document.getElementById('create-menu-form');

        if (toggle && form) {
          toggle.addEventListener('change', function (e) {
            if (e.target.checked) {
              form.reset();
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
      %{key: :title, label: "Name", width: "w-60"},
      %{key: :icon, label: "Icon", width: "w-40"},
      %{key: :uri, label: "Router", width: "w-80"},
      %{key: :created_at, label: "Create Time", width: "w-47"},
      %{key: :updated_at, label: "Update Time", width: "w-47"}
    ]
    {:ok,
      socket
      |> assign(:page_title, "Menu Management")
      |> assign(:menus, [])
      |> assign(:trigger_submit, false)
      |> assign(:drawer_checked, false)
      |> assign(:form, nil)
      |> assign(:columns, columns)
      |> assign(:visible_columns, Enum.map(columns, & &1.key))
      |> assign(:visible_all_field, true)
      |> assign(:expanded_ids, [])}
  end

  @impl true
  def handle_params(params, _uri, socket) do
    form_data = %{"title" => nil, "icon" => nil, "uri" => nil, "roles" => [], "permission_id" => []}
    page_size = 10
    page      = Map.get(params, "page", 1)

    {menus, total} =
      Menu.list_menus(
        page: page
      )

    roles = Role.get_all()
    permissions = Permission.get_all()
    parent_node = Menu.parent_node()

    {:noreply,
    socket
    |> assign(:menus, menus)
    |> assign(:roles, roles)
    |> assign(:permissions, permissions)
    |> assign(:parent_node, parent_node)
    |> assign(:total, total)
    |> assign(:page, page)
    |> assign(:page_size, page_size)
    |> assign(:drawer_checked, false)
    |> assign(:create_form, to_form(form_data))}
  end

  @impl true
  def handle_event("create", _params, socket) do
    {:noreply,
    socket
    |> assign(:trigger_submit, true)}
  end

  @impl true
  def handle_event("edit", %{"id" => id}, socket) do
    menu = Menu.get_menu_role!(id)
    new_parent = if menu.parent != nil do
      %{"id" => Integer.to_string(menu.parent.id), "title" => menu.parent.title}
    else
      %{"id" => "", "title" => "ROOT"}
    end

    new_menu = Map.put(menu, :parent, new_parent)
    form_data = EctoMenu.changeset(new_menu, %{})
    parent_node = Menu.parent_node(id)

    {:noreply,
    socket
    |> assign(:create_form, to_form(form_data))
    |> assign(:parent_node, parent_node)
    |> assign(:drawer_checked, true)}
  end

  @impl true
  def handle_event("add", %{"id" => id}, socket) do
    menu = Menu.get_menu!(id)
    new_parent = %{"id" => Integer.to_string(menu.id), "title" => menu.title}

    form_data = %{"parent" => new_parent,"title" => nil, "icon" => nil, "uri" => nil, "roles" => [], "permission_id" => []}
    parent_node = Menu.parent_node(id)

    {:noreply,
    socket
    |> assign(:create_form, to_form(form_data))
    |> assign(:parent_node, parent_node)
    |> assign(:drawer_checked, true)}
  end

  @impl true
  def handle_event("close_drawer", _params, socket) do
    form_data = %{"title" => nil, "icon" => nil, "uri" => nil, "roles" => [], "permission_id" => []}
    send_update(DemoWeb.IconPicker, id: "menu-icon-picker", reload: true)
    send_update(DemoWeb.MultiSelect, id: "form-role-multi-select", reload: true)
    send_update(DemoWeb.MultiSelect, id: "form-permission-multi-select", reload: true)
    send_update(DemoWeb.TreeSelect, id: "tree-select", reload: true)
    {:noreply,
    socket
    |> assign(:create_form, to_form(form_data))
    |> assign(:drawer_checked, false)}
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
  def handle_event("toggle_menu", %{"id" => id}, socket) do
    id = String.to_integer(id)

    expanded_ids =
      if id in socket.assigns.expanded_ids do
        socket.assigns.expanded_ids -- [id]
      else
        [id | socket.assigns.expanded_ids]
      end

    {:noreply, assign(socket, :expanded_ids, expanded_ids)}
  end

  @impl true
  def handle_info({:paginate, paginate}, socket) do
    q = socket.assigns.q
    page  = Map.get(paginate, :page, 1)
    page_size  = Map.get(paginate, :page_size, 20)

    {menus, total} =
      Menu.list_menus(
        q: q,
        page: page,
        page_size: page_size
      )

    {:noreply,
    socket
    |> assign(:menus, menus)
    |> assign(:page, page)
    |> assign(:page_size, page_size)
    |> assign(:total, total)
    |> assign(:selected_ids, [])
    |> assign(:all_selected, false)}
  end

end
