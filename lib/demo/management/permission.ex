defmodule Demo.Management.Permission do
  use Ecto.Schema
  import Ecto.Changeset

  schema "permissions" do
    field :name, :string
    field :slug, :string
    field :http_method, :string
    field :http_path, :string

    timestamps(type: :utc_datetime)
  end

  def changeset(permission, attrs) do
    permission
    |> cast(attrs, [:name, :slug, :http_method, :http_path])
    |> validate_required([:name, :slug])
    |> unique_constraint([:name, :slug], name: :permissions_name_slug_index)
  end

end
