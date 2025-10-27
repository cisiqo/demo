defmodule DemoWeb.IconPicker do
  use Phoenix.LiveComponent
  alias Phoenix.LiveView.JS

  require Logger

  @icons ~w(
    user
    academic-cap
    adjustments-horizontal
    adjustments-vertical
    archive-box
    arrow-down
    arrow-left
    arrow-right
    arrow-up
    bars-2
    bars-3
    bars-4
    bell
    bookmark
    briefcase
    building-office
    calendar
    camera
    chart-bar
    chat-bubble-left
    check
    chevron-down
    chevron-left
    chevron-right
    chevron-up
    clipboard
    cloud
    code-bracket
    cog
    cube
    currency-dollar
    device-phone-mobile
    document
    envelope
    exclamation-triangle
    eye
    flag
    folder
    globe-alt
    heart
    home
    inbox
    information-circle
    key
    link
    lock-closed
    magnifying-glass
    map
    moon
    pencil
    photo
    play
    plus
    question-mark-circle
    shield-check
    sparkles
    star
    sun
    tag
    trash
    user
    users
    wrench-screwdriver
  )

  attr :id, :string, required: true
  attr :value, :string, default: nil
  attr :field, :atom, default: nil

  def render(assigns) do
    ~H"""
    <div id={@id} class="relative w-64">
      <div class="flex items-center space-x-3" phx-click={JS.toggle(to: "##{@id}-dropdown")}>
        <div class="flex">
          <Heroicons.icon :if={@value} name={@value} type="solid" class="h-5 w-5" />
        </div>
        <%= if @value do %>
          <%= @value %>
        <% end %>
        <input type="text"
          id="icon_picker-input"
          class="rounded px-2 py-1 w-full"/>

        <input type="hidden" name={@field} value={@value} />
      </div>

      <div id={"#{@id}-dropdown"}
        phx-click-away={JS.hide(to: "##{@id}-dropdown")}
        class="absolute bg-white border shadow rounded p-2 mt-1 w-60 z-50 hidden">

        <div class="grid grid-cols-5 gap-2 max-h-48 overflow-y-auto">
          <%= for icon <- @icons do %>
            <div class="p-2 border rounded hover:bg-gray-100 cursor-pointer flex justify-center"
                phx-click="select"
                phx-value-icon={icon}
                phx-target={@myself}>
              <Heroicons.icon name={icon} type="solid" class="h-5 w-5" />
            </div>
          <% end %>
        </div>
      </div>
    </div>
    """
  end

  def update(assigns, socket) do
    if Map.get(assigns, :reload) do
      {:ok,
        socket
        |> assign(assigns)
        |> assign(:value, nil)
        |> assign_new(:icons, fn -> @icons end)}
    else
      {:ok,
      socket
      |> assign(assigns)
      |> assign_new(:icons, fn -> @icons end)}
    end
  end

  def handle_event("select", %{"icon" => icon}, socket) do
    {:noreply, assign(socket, :value, icon)}
  end
end
