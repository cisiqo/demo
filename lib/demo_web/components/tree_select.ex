defmodule DemoWeb.TreeSelect do
  use Phoenix.LiveComponent

  alias Phoenix.LiveView.JS

  require Logger

  attr :id, :string, required: true
  attr :options, :list, required: true
  attr :selected, :list, default: []
  attr :placeholder, :string, default: "ROOT"

  def render(assigns) do
    ~H"""
    <div id={@id} class="relative w-80">
      <div class="flex flex-wrap items-center gap-1 rounded px-2 py-1 bg-neutral-100 cursor-text"
          phx-click={JS.show(to: "##{@id}-modal")}>
        <%= for select <- @selected do %>
          <%= Map.get(select, "title") %>
          <input type="hidden" name={@name} value={Map.get(select, "id")} />
        <% end %>
        <input type="text"
              id="multi_select-input"
              placeholder={if @selected == [], do: @placeholder, else: ""}
              class="flex-1 outline-none border-none bg-transparent p-1 text-sm w-full" readonly/>
      </div>

      <div id={"#{@id}-modal"} class="absolute mt-1 w-full bg-white border rounded shadow max-h-60 overflow-y-auto z-50 hidden" phx-click-away={JS.hide()}>
        <div
          class={["p-2 cursor-pointer hover:bg-primary hover:text-white",
          (%{"id" => "", "title" => "ROOT"} in @selected && "bg-primary text-white")]}
          phx-click="toggle_option"
          phx-target={@myself}
          phx-value-id=""
          phx-value-title="ROOT"
        >
          ├ ROOT
        </div>
        <%= for option <- @options do %>
          <%= render_node(option, 0, @selected, @myself) %>
        <% end %>
      </div>
    </div>
    """
  end

  defp render_node(option, level, selected, myself) do
    assigns = %{option: option, level: level, myself: myself, selected: selected, select: %{"id" => Integer.to_string(option.id), "title" => option.title}}

    ~H"""
    <div
      class={["pl-#{@level * 4} p-2 cursor-pointer hover:bg-primary hover:text-white",
        (@select in @selected && "bg-primary text-white")
      ]}
      phx-click="toggle_option"
      phx-target={@myself}
      phx-value-id={@option.id}
      phx-value-title={@option.title}
    >
      ├ <%= @option.title %>
    </div>

    <%= if is_list(@option.children) and length(@option.children) > 0 do %>
      <%= for child <- @option.children do %>
        <%= render_node(child, @level + 1, @selected, @myself) %>
      <% end %>
    <% end %>
    """
  end

  def update(assigns, socket) do
    if Map.get(assigns, :reload) do
      {:ok,
      socket
        |> assign(:selected, [])}
    else
      {:ok,
      socket
        |> assign(assigns)}
    end
  end

  def handle_event("toggle_option", option, socket) do
    {:noreply, assign(socket, :selected, [option])}
  end


  def handle_event("remove_option", option, socket) do
    {:noreply, assign(socket, :selected, socket.assigns.selected -- [option])}
  end

end
