defmodule DemoWeb.Helper do

  defp default_timezone do
    Application.get_env(:demo, :default_timezone, "UTC")
  end

  def format_datetime(nil), do: ""

  def format_datetime(%DateTime{} = dt) do
    dt
    |> DateTime.shift_zone!(default_timezone())
    |> Calendar.strftime("%Y-%m-%d %H:%M:%S")
  end

  def format_datetime(%NaiveDateTime{} = ndt) do
    ndt
    |> DateTime.from_naive!("Etc/UTC")
    |> format_datetime()
  end

  def format_datetime(iso8601) when is_binary(iso8601) do
    case DateTime.from_iso8601(iso8601) do
      {:ok, dt, _} -> format_datetime(dt)
      _ -> iso8601
    end
  end

end
