defmodule DemoWeb.SystemLive.Logs do
  use DemoWeb, :live_view

  alias Demo.OperationLog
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
              <span class="text-xl ml-2">Logger List</span>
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
                    <li><.link href={~p"/system/logs/#{Enum.join(@selected_ids, ",")}"} method="delete">Delete</.link></li>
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
                <div class="join">
                  <.link href={~p"/system/logs/export/all"} method="post" target="_blank" class="btn join-item">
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
                      <li><.link href={~p"/system/logs/export/all"} method="post" target="_blank">All</.link></li>
                      <li><.link href={~p"/system/logs/export/#{Enum.map(@logs, & &1.id) |> Enum.join(",")}"} method="post" target="_blank">Current Page</.link></li>
                      <%= if @selected_ids != [] do %>
                        <li><.link href={~p"/system/logs/export/#{Enum.join(@selected_ids, ",")}"} method="post" target="_blank">Selected Row</.link></li>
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
              <%= for log <- @logs do %>
                <tr>
                  <td>
                    <input
                      type="checkbox"
                      class="checkbox"
                      value={log.id}
                      phx-click="toggle_one"
                      phx-value-id={log.id}
                      checked={log.id in @selected_ids} />
                  </td>
                  <%= for col <- @columns do %>
                    <%= if col.key in @visible_columns and col.key not in [:name, :params, :created_at] do %>
                      <td><%= Map.get(log, col.key) %></td>
                    <% end %>
                     <%= if  col.key in @visible_columns and col.key == :name do %>
                      <td><%= log.user.name %></td>
                    <% end %>
                    <%= if  col.key in @visible_columns and col.key == :params do %>
                      <td><%= if(Map.get(log, col.key) == nil or map_size(Map.get(log, col.key)) == 0, do: "", else: Jason.encode!(Map.get(log, col.key), pretty: true)) %></td>
                    <% end %>
                  <% end %>
                  <%= if :created_at in @visible_columns do %>
                    <td><%= format_datetime(log.inserted_at) %></td>
                  <% end %>

                  <td>
                    <div class="dropdown dropdown-end">
                      <div tabindex="0">
                        <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="size-5">
                          <path stroke-linecap="round" stroke-linejoin="round" d="M12 6.75a.75.75 0 1 1 0-1.5.75.75 0 0 1 0 1.5ZM12 12.75a.75.75 0 1 1 0-1.5.75.75 0 0 1 0 1.5ZM12 18.75a.75.75 0 1 1 0-1.5.75.75 0 0 1 0 1.5Z" />
                        </svg>
                      </div>
                      <ul tabindex="0" class={"dropdown-content menu bg-base-100 rounded-box w-17 p-2 shadow-sm #{if @drawer_checked, do: "hidden"}"}>
                        <li><.link href={~p"/system/logs/#{log.id}"} method="delete">删除</.link></li>
                      </ul>
                    </div>
                  </td>
                </tr>
              <% end %>
            </tbody>
          </table>
        </div>

        <!-- 分页 -->
        <div class="shrink-0">
          <.live_component
            module={DemoWeb.Pagination}
            id="logs-pagination"
            page={@page}
            page_size={@page_size}
            total={@total}
          />
        </div>
      </div>
    </Layouts.main>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    columns = [
      %{key: :id, label: "ID", width: "w-15"},
      %{key: :name, label: "User", width: "w-30"},
      %{key: :method, label: "Method", width: "w-20"},
      %{key: :path, label: "Path", width: "w-45"},
      %{key: :params, label: "Parameters", width: nil},
      %{key: :ip, label: "IP", width: "w-30"},
      %{key: :created_at, label: "Create Time", width: "w-47"}
    ]
    {:ok,
      socket
      |> assign(:page_title, "Operation Logs")
      |> assign(:logs, [])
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
    page_size = 10
    page      = Map.get(params, "page", 1)
    q         = Map.get(params, "q", "")

    {logs, total} =
      OperationLog.list_logs(
        page: page,
        q: q
      )

    {:noreply,
    socket
    |> assign(:logs, logs)
    |> assign(:total, total)
    |> assign(:page, page)
    |> assign(:page_size, page_size)
    |> assign(:q, q)
    |> assign(:drawer_checked, false)}
  end

  @impl true
  def handle_event("search", %{"q" => q}, socket) do
    page = socket.assigns.page
    page_size = socket.assigns.page_size
    {logs, total} =
      OperationLog.list_logs(
        q: q,
        page: page,
        page_size: page_size
      )

    {:noreply,
    socket
    |> assign(:logs, logs)
    |> assign(:total, total)
    |> assign(:q, q)}
  end

  @impl true
  def handle_event("reset_search", _params, socket) do
    page_size = 10
    page      = 1
    q         = ""
    {logs, total} =
      OperationLog.list_logs(
        q: q
      )

    {:noreply,
    socket
    |> assign(:logs, logs)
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
      ids = Enum.map(socket.assigns.logs, & &1.id)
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

    all_selected = length(selected_ids) == length(socket.assigns.logs)

    {:noreply,
     socket
     |> assign(:selected_ids, selected_ids)
     |> assign(:all_selected, all_selected)}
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

    {logs, total} =
      OperationLog.list_logs(
        q: q,
        page: page,
        page_size: page_size
      )

    {:noreply,
    socket
    |> assign(:logs, logs)
    |> assign(:page, page)
    |> assign(:page_size, page_size)
    |> assign(:total, total)
    |> assign(:selected_ids, [])
    |> assign(:all_selected, false)}
  end

end
