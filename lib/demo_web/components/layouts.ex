defmodule DemoWeb.Layouts do
  @moduledoc """
  This module holds layouts and related functionality
  used by your application.
  """
  use DemoWeb, :html

  # Embed all files in layouts/* within this module.
  # The default root.html.heex file contains the HTML
  # skeleton of your application, namely HTML headers
  # and other static content.
  embed_templates "layouts/*"

  @doc """
  Renders your app layout.

  This function is typically invoked from every template,
  and it often contains your application menu, sidebar,
  or similar.

  ## Examples

      <Layouts.app flash={@flash}>
        <h1>Content</h1>
      </Layouts.app>

  """
  attr :flash, :map, required: true, doc: "the map of flash messages"

  attr :current_scope, :map,
    default: nil,
    doc: "the current [scope](https://hexdocs.pm/phoenix/scopes.html)"

  slot :inner_block, required: true

  def app(assigns) do
    ~H"""
    <main class="px-4 py-20 sm:px-6 lg:px-8">
      <div class="mx-auto max-w-2xl space-y-4">
        {render_slot(@inner_block)}
      </div>
    </main>

    <.flash_group flash={@flash} />
    """
  end

  @doc """
  Shows the flash group with standard titles and content.

  ## Examples

      <.flash_group flash={@flash} />
  """
  attr :flash, :map, required: true, doc: "the map of flash messages"
  attr :id, :string, default: "flash-group", doc: "the optional id of flash container"

  def flash_group(assigns) do
    ~H"""
    <div id={@id} aria-live="polite">
      <.flash kind={:info} flash={@flash} />
      <.flash kind={:error} flash={@flash} />

      <.flash
        id="client-error"
        kind={:error}
        title={gettext("We can't find the internet")}
        phx-disconnected={show(".phx-client-error #client-error") |> JS.remove_attribute("hidden")}
        phx-connected={hide("#client-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>

      <.flash
        id="server-error"
        kind={:error}
        title={gettext("Something went wrong!")}
        phx-disconnected={show(".phx-server-error #server-error") |> JS.remove_attribute("hidden")}
        phx-connected={hide("#server-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>
    </div>
    """
  end

  attr :flash, :map, required: true, doc: "the map of flash messages"

  attr :current_scope, :map,
    default: nil,
    doc: "the current [scope](https://hexdocs.pm/phoenix/scopes.html)"

  slot :inner_block, required: true

  def main(assigns) do
    assigns = assign(assigns, :menus, Demo.Menu.all_menus())
    ~H"""
    <div class="flex flex-row min-h-screen">
      <aside class="fixed top-0 left-0 h-screen w-54 shadow-md border-r-1 border-gray-200 bg-base-100">
        <header class="navbar flex pl-4">
          <div class="w-full flex-none text-xl text-center">
            <%= Application.get_env(:demo, :default_name, "Management") %>
          </div>
        </header>
        <nav class="flex-1 overflow-y-auto">
          <ul class="menu p-2 space-y-2 rounded-box w-54">
            <%= for menu <- @menus do %>
              <%= if menu.children == [] do %>
                <li>
                  <.link navigate={menu.uri}><%= menu.title %></.link>
                </li>
              <% else %>
                <li>
                  <details open>
                    <summary><%= menu.title %></summary>
                    <ul>
                      <%= for child <- menu.children do %>
                        <li><.link navigate={child.uri}><%= child.title %></.link></li>
                      <% end %>
                    </ul>
                  </details>
                </li>
              <% end %>
            <% end %>
          </ul>
        </nav>
      </aside>

      <div class="flex-1 flex flex-col ml-54">
          <header class="fixed top-0 left-54 right-0 h-14 shadow-sm border-b border-gray-200 bg-base-100 z-1">
            <div class="flex flex-row-reverse h-full">
              <div>
                <ul class="flex flex-row space-x-4 h-full items-center">
                  <li>
                    <div class="dropdown dropdown-end h-full">
                      <div tabindex="0" role="button" class="btn btn-ghost h-14 flex items-center">
                        <div class="btn btn-ghost btn-circle avatar">
                          <div class="w-10 rounded-full">
                            <div class="avatar avatar-placeholder">
                              <div class="bg-neutral text-neutral-content w-8 rounded-full">
                                <span class="text-xs">{ assigns.current_scope.user.name |> String.capitalize() |> String.slice(0, 2)}</span>
                              </div>
                            </div>
                          </div>
                        </div>
                        <span>{assigns.current_scope.user.name |> String.capitalize()}</span>
                      </div>
                      <ul
                        tabindex="0"
                        class="menu menu-sm dropdown-content bg-base-100 rounded-box z-1 w-42 p-2 shadow">
                        <li><.link navigate={~p"/users/settings"}>Settings</.link></li>
                        <li><.link href={~p"/users/log-out"} method="delete">Log out</.link></li>
                      </ul>
                    </div>
                  </li>
                </ul>
              </div>
            </div>
          </header>
        <main class="flex-1 overflow-y-auto relative mt-14">
          <div class="absolute left-0 top-0 size-full">
            <div class="h-full p-4">
              {render_slot(@inner_block)}
            </div>
          </div>
        </main>
      </div>
    </div>

    <.flash_group flash={@flash} />
    """
  end
end
