defmodule DemoWeb.SystemLive.Permission do
  use DemoWeb, :live_view
  on_mount {DemoWeb.Plugs.OperationLogger, :log}

  alias Demo.Permission
  alias Demo.Management.Permission, as: EctoPermission
  alias Phoenix.LiveView.JS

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
              <span class="text-xl ml-2">Permission List</span>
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
                    <li><.link href={~p"/system/permission/#{Enum.join(@selected_ids, ",")}"} method="delete">Delete</.link></li>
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
                      <label for="my-drawer-4" id="drawer-button" class="drawer-button btn btn-primary">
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

                        <.form for={@create_form} id="create-permission-form"
                          class="flex flex-col space-y-4 flex-1"
                          action={~p"/system/permission"}
                          phx-submit="create"
                          phx-trigger-action={@trigger_submit}>

                          <input type="hidden" name="permission[id]" value={if(@create_form[:id].value != nil, do: @create_form[:id].value)} />

                          <div class="form-control">
                            <label class="input w-64">
                              Slug
                              <input type="text" class="grow" name="permission[slug]" value={@create_form[:slug].value}  placeholder="Slug" />
                            </label>
                          </div>

                          <div class="form-control">
                            <label class="input w-64">
                              Name
                              <input type="text" class="grow" name="permission[name]" value={@create_form[:name].value} placeholder="Name" />
                            </label>
                          </div>

                          <.live_component
                              module={DemoWeb.MultiSelect}
                              id="form-multi-select"
                              placeholder="http方法"
                              name="permission[http_method][]"
                              options={["GET","POST","PUT","DELETE","OPTIONS","PATCH","HEAD"]}
                              selected={if(@create_form[:http_method].value != nil, do: String.split(@create_form[:http_method].value, ","), else: [])}
                            />

                          <textarea class="textarea bg-neutral-100" name="permission[http_path]" placeholder="http路径">{@create_form[:http_path].value}</textarea>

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
                </div>

                <div class="join">
                  <.link href={~p"/system/permission/export/all"} method="post" target="_blank" class="btn join-item">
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
                      <li><.link href={~p"/system/permission/export/all"} method="post" target="_blank">All</.link></li>
                      <li><.link href={~p"/system/permission/export/#{Enum.map(@permissons, & &1.id) |> Enum.join(",")}"} method="post" target="_blank">Current Page</.link></li>
                      <%= if @selected_ids != [] do %>
                        <li><.link href={~p"/system/permission/export/#{Enum.join(@selected_ids, ",")}"} method="post" target="_blank">Selected Row</.link></li>
                      <% else %>
                        <li><a>Selected Row</a></li>
                      <% end %>
                    </ul>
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
                    <label>
                      <input type="text" field={@form[:q]} name="q" value={@q} placeholder="Input Please" class="input w-64" phx-change="search" />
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
              <%= for permisson <- @permissons do %>
                <tr>
                  <td>
                    <input
                      type="checkbox"
                      class="checkbox"
                      value={permisson.id}
                      phx-click="toggle_one"
                      phx-value-id={permisson.id}
                      checked={permisson.id in @selected_ids} />
                  </td>
                  <%= for col <- @columns do %>
                    <%= if col.key in @visible_columns and col.key in [:id, :slug, :name] do %>
                      <td><%= Map.get(permisson, col.key) %></td>
                    <% end %>
                  <% end %>
                  <%= if :route in @visible_columns do %>
                    <td>
                      <%= route(permisson.http_method, permisson.http_path) %>
                    </td>
                  <% end %>
                  <%= if :created_at in @visible_columns do %>
                    <td><%= format_datetime(permisson.inserted_at) %></td>
                  <% end %>
                  <%= if :updated_at in @visible_columns do %>
                    <td><%= format_datetime(permisson.updated_at) %></td>
                  <% end %>
                  <td>
                    <div class="dropdown dropdown-end">
                      <div tabindex="0" class="cursor-pointer">
                        <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="size-5">
                          <path stroke-linecap="round" stroke-linejoin="round" d="M12 6.75a.75.75 0 1 1 0-1.5.75.75 0 0 1 0 1.5ZM12 12.75a.75.75 0 1 1 0-1.5.75.75 0 0 1 0 1.5ZM12 18.75a.75.75 0 1 1 0-1.5.75.75 0 0 1 0 1.5Z" />
                        </svg>
                      </div>
                      <ul tabindex="0" class={"dropdown-content menu bg-base-100 rounded-box w-17 p-2 shadow-sm #{if @drawer_checked, do: "hidden"}"}>
                        <li><label phx-click="edit" phx-value-id={permisson.id}>Edit</label></li>
                        <li><.link href={~p"/system/permission/#{permisson.id}"} method="delete">Delete</.link></li>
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
            id="permissions-pagination"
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
        const form = document.getElementById('create-permission-form');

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

  defp route(method, path) do
    if path != nil do
      path = path |> String.split("\n")
      if method != nil do
        method = method |> String.split(",")
        method = Enum.map(method,fn x -> "<div class='badge badge-info'>" <> x <> "</div>" end)
        path = Enum.map(path, fn x -> Enum.join(method, " ") <> " " <> x end)
        path |> Enum.join("<br/>") |> Phoenix.HTML.raw()
      else
        path = Enum.map(path, fn x -> "<div class='badge badge-info'>ANY</div>" <> " " <> x end)
        path |> Enum.join("<br/>") |> Phoenix.HTML.raw()
      end
    else
      path
    end
  end

  @impl true
  def mount(_params, _session, socket) do
    columns = [
      %{key: :id, label: "ID", width: "w-15"},
      %{key: :slug, label: "Slug", width: "w-40"},
      %{key: :name, label: "Name", width: "w-40"},
      %{key: :route, label: "Router", width: nil},
      %{key: :created_at, label: "Create Time", width: "w-47"},
      %{key: :updated_at, label: "Update Time", width: "w-47"}
    ]
    {:ok,
      socket
      |> assign(:page_title, "Permission Management")
      |> assign(:permissons, [])
      |> assign(:q, "")
      |> assign(:selected_ids, [])
      |> assign(:trigger_submit, false)
      |> assign(:all_selected, false)
      |> assign(:drawer_checked, false)
      |> assign(:form, nil)
      |> assign(:columns, columns)
      |> assign(:visible_columns, Enum.map(columns, & &1.key))
      |> assign(:visible_all_field, true)}
  end

  @impl true
  def handle_params(params, _uri, socket) do
    form_data = %{"name" => nil, "slug" => nil, "http_method" => nil, "http_path" => nil}
    page_size = 10
    page      = Map.get(params, "page", 1)
    q         = Map.get(params, "q", "")

    {permissons, total} =
      Permission.list_permissions(
        page: page,
        q: q
      )

    {:noreply,
    socket
    |> assign(:permissons, permissons)
    |> assign(:total, total)
    |> assign(:page, page)
    |> assign(:page_size, page_size)
    |> assign(:q, q)
    |> assign(:drawer_checked, false)
    |> assign(:create_form, to_form(form_data))}
  end

  @impl true
  def handle_event("search", %{"q" => q}, socket) do
    page = socket.assigns.page
    page_size = socket.assigns.page_size
    {permissons, total} =
      Permission.list_permissions(
        q: q,
        page: page,
        page_size: page_size
      )

    {:noreply,
    socket
    |> assign(:permissons, permissons)
    |> assign(:total, total)
    |> assign(:q, q)}
  end

  @impl true
  def handle_event("reset_search", _params, socket) do
    page_size = 10
    page      = 1
    q         = ""
    {permissons, total} =
      Permission.list_permissions(
        q: q
      )

    {:noreply,
    socket
    |> assign(:permissons, permissons)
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
      ids = Enum.map(socket.assigns.permissons, & &1.id)
      {:noreply, assign(socket, selected_ids: ids, all_selected: true)}
    end
  end

  @impl true
  def handle_event("toggle_one", %{"id" => id}, socket) do
    id = String.to_integer(id)
    selected_ids =
      if id in socket.assigns.selected_ids do
        List.delete(socket.assigns.selected_ids, id)
      else
        [id | socket.assigns.selected_ids]
      end

    all_selected = length(selected_ids) == length(socket.assigns.permissons)

    {:noreply,
     socket
     |> assign(:selected_ids, selected_ids)
     |> assign(:all_selected, all_selected)}
  end

  @impl true
  def handle_event("create", _params, socket) do
    {:noreply,
    socket
    |> assign(:trigger_submit, true)}
  end

  @impl true
  def handle_event("edit", %{"id" => id}, socket) do
    permission = Permission.get_permission!(id)
    form_data = EctoPermission.changeset(permission, %{})

    {:noreply,
    socket
    |> assign(:create_form, to_form(form_data))
    |> assign(:drawer_checked, true)}
  end

  @impl true
  def handle_event("close_drawer", _params, socket) do
    form_data = %{"name" => nil, "slug" => nil, "http_method" => nil, "http_path" => nil}
    send_update(DemoWeb.MultiSelect, id: "form-multi-select", reload: true)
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
  def handle_info({:paginate, paginate}, socket) do
    q = socket.assigns.q
    page  = Map.get(paginate, :page, 1)
    page_size  = Map.get(paginate, :page_size, 20)

    {permissons, total} =
      Permission.list_permissions(
        q: q,
        page: page,
        page_size: page_size
      )

    {:noreply,
    socket
    |> assign(:permissons, permissons)
    |> assign(:page, page)
    |> assign(:page_size, page_size)
    |> assign(:total, total)
    |> assign(:selected_ids, [])
    |> assign(:all_selected, false)}
  end

end
