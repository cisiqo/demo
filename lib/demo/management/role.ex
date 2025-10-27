defmodule Demo.Management.Role do
  use Ecto.Schema
  import Ecto.Changeset

  schema "roles" do
    field :name, :string
    field :slug, :string

    many_to_many :permissions, Demo.Management.Permission,
      join_through: Demo.Management.RolePermissions,
      on_replace: :delete

    timestamps(type: :utc_datetime)
  end

  def changeset(role, attrs) do
    role
    |> cast(attrs, [:name, :slug])
    |> validate_required([:name])
    |> unique_constraint(:name, name: :roles_name_index)
  end

  def update_permissions(role, permissions) do
    role
    |> put_assoc(:permissions, permissions)
  end

end
