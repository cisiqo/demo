defmodule Demo.Management.RolePermissions do
  use Ecto.Schema

  schema "role_permissions" do
    belongs_to :role, Demo.Management.Role
    belongs_to :permission, Demo.Management.Permission

    timestamps(type: :utc_datetime)
  end

end
