defmodule DemoWeb.Pagination do
  use Phoenix.LiveComponent

  def render(assigns) do
    ~H"""
    <div class="flex items-center justify-between px-4 py-2 bg-white">
      <div class="flex items-center space-x-2 text-sm">
        <span>共 <%= @total %> 条记录</span>
        <.form for={%{}} phx-change="change_page_size" phx-value-page={@page} phx-target={@myself}>
          <select name="size" class="border rounded px-2 py-1 text-sm">
            <%= for size <- [10, 20, 50, 100] do %>
              <option value={size} selected={@page_size == size}><%= size %>条/页</option>
            <% end %>
          </select>
        </.form>
      </div>

      <!-- 右侧：分页按钮 -->
      <div class="flex items-center space-x-1">
        <!-- 首页 -->
        <%= pagination_button("|<", 1, @page > 1, @myself) %>

        <!-- 上一页（跳10页 / 跳1页） -->
        <%= pagination_button("<<", max(@page - 10, 1), @page > 1, @myself) %>
        <%= pagination_button("<", max(@page - 1, 1), @page > 1, @myself) %>

        <!-- 中间页码 -->
        <%= for p <- page_range(@page, total_pages(@total, @page_size)) do %>
          <%= if p == @page do %>
            <span class="px-3 py-1 border rounded bg-blue-500 text-white text-sm"><%= p %></span>
          <% else %>
            <button
              class="px-3 py-1 border rounded text-sm hover:bg-gray-100"
              phx-click="change_page"
              phx-value-page={p}
              phx-value-page_size={@page_size}
              phx-target={@myself}
            ><%= p %></button>
          <% end %>
        <% end %>

        <!-- 下一页（跳1页 / 跳10页） -->
        <%= pagination_button(">", min(@page + 1, total_pages(@total, @page_size)), @page < total_pages(@total, @page_size), @myself) %>
        <%= pagination_button(">>", min(@page + 10, total_pages(@total, @page_size)), @page < total_pages(@total, @page_size), @myself) %>

        <!-- 末页 -->
        <%= pagination_button(">|", total_pages(@total, @page_size), @page < total_pages(@total, @page_size), @myself) %>
      </div>

    </div>
    """
  end

  defp total_pages(total, page_size) when page_size > 0 do
    div(total + page_size - 1, page_size)
  end

  defp pagination_button(label, page, enabled?, myself) do
    assigns = %{label: label, page: page, enabled?: enabled?, myself: myself}

    ~H"""
    <button
      class={[
        "px-2 py-1 border rounded text-sm",
        @enabled? && "hover:bg-gray-100",
        !@enabled? && "opacity-50 cursor-not-allowed"
      ]}
      phx-click="change_page"
      phx-value-page={@page}
      phx-target={@myself}
      disabled={!@enabled?}
    >
      <%= @label %>
    </button>
    """
  end

  defp page_range(current, total) do
    left = max(current - 2, 1)
    right = min(current + 2, total)

    range =
      cond do
        right - left < 4 and left > 1 ->
          (max(right - 4, 1))..right

        right - left < 4 and right < total ->
          left..min(left + 4, total)

        left < right ->
          left..right

        true ->
          1..left
      end

    Enum.to_list(range)
  end

  def handle_event("change_page", params, socket) do
    page = Map.get(params, "page")
    page_size = Map.get(params, "page_size")
    send(self(), {:paginate, %{page: String.to_integer(page), page_size: String.to_integer(page_size)}})
    {:noreply, socket}
  end

  def handle_event("change_page_size", params, socket) do
    page = Map.get(params, "page")
    page_size = Map.get(params, "size")
    send(self(), {:paginate, %{page: String.to_integer(page), page_size: String.to_integer(page_size)}})
    {:noreply, socket}
  end

end
