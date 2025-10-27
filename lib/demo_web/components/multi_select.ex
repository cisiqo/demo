defmodule DemoWeb.MultiSelect do
  use Phoenix.LiveComponent

  alias Phoenix.LiveView.JS

  attr :id, :string, required: true
  attr :options, :list, required: true
  attr :selected, :list, default: []
  attr :placeholder, :string, default: "Select options"
  attr :multiple, :boolean, default: true

  def render(assigns) do
    ~H"""
    <div id={@id} class="relative w-80">
      <div class="flex flex-wrap items-center gap-1 border-2 border-zinc-300 rounded px-2 py-1 bg-neutral-100 cursor-text"
          phx-click={JS.show(to: "##{@id}-modal")}>
          <%= for select <- @selected do %>
            <span class="badge badge-primary gap-1">
              <%= if is_struct(select) do %>
                {select.name}
                <button type="button" phx-click="remove_option2" phx-value-option={select.id} phx-target={@myself}>✕</button>
                <input type="hidden" name={@name} value={select.id} />
              <% else %>
                {select}
                <button type="button" phx-click="remove_option" phx-value-option={select} phx-target={@myself}>✕</button>
                <input type="hidden" name={@name} value={select} />
              <% end %>
            </span>
          <% end %>
        <input type="text"
              id={"#{@id}-multi_select-input"}
              placeholder={if @selected == [], do: @placeholder, else: ""}
              class="flex-1 outline-none border-none bg-transparent p-1 text-sm w-full" />
      </div>

      <div id={"#{@id}-modal"} class="absolute mt-1 w-full bg-white border rounded shadow max-h-60 overflow-y-auto z-50 hidden" phx-click-away={JS.hide()}>
        <%= for option <- @options do %>
          <%= if is_struct(option) do %>
            <div class={[
              "p-2 cursor-pointer hover:bg-primary hover:text-white",
              (option in @selected && "bg-primary text-white")
            ]}
              phx-click="toggle_option2"
              phx-target={@myself}
              phx-value-option={option.id}>
              <%= option.name %>
            </div>
          <% else %>
            <div class={[
              "p-2 cursor-pointer hover:bg-primary hover:text-white",
              (option in @selected && "bg-primary text-white")
            ]}
              phx-click="toggle_option"
              phx-target={@myself}
              phx-value-option={option}>
              <%= option %>
            </div>
          <% end %>
        <% end %>
      </div>
    </div>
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

  def handle_event("toggle_option", %{"option" => option}, %{assigns: %{multiple: false}} = socket) do
    {:noreply, assign(socket, :selected, [option])}
  end

  def handle_event("toggle_option", %{"option" => option}, socket) do
    selected =
      if option in socket.assigns.selected do
        socket.assigns.selected -- [option]
      else
        socket.assigns.selected ++ [option]
      end

    {:noreply, assign(socket, :selected, selected)}
  end

  def handle_event("toggle_option2", %{"option" => option}, %{assigns: %{multiple: false}} = socket) do
    new_option = Enum.find(socket.assigns.options, fn x -> x.id == String.to_integer(option) end)
    {:noreply, assign(socket, :selected, [new_option])}
  end

  def handle_event("toggle_option2", %{"option" => option}, socket) do
    new_option = Enum.find(socket.assigns.options, fn x -> x.id == String.to_integer(option) end)

    selected =
      if new_option in socket.assigns.selected do
        socket.assigns.selected -- [new_option]
      else
        socket.assigns.selected ++ [new_option]
      end

    {:noreply, assign(socket, :selected, selected)}
  end

  def handle_event("remove_option", %{"option" => option}, socket) do
    {:noreply, assign(socket, :selected, socket.assigns.selected -- [option])}
  end

  def handle_event("remove_option2", %{"option" => option}, socket) do
    new_option = Enum.find(socket.assigns.selected, fn x -> x.id == String.to_integer(option) end)
    {:noreply, assign(socket, :selected, socket.assigns.selected -- [new_option])}
  end

end
