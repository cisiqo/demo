defmodule Demo.Management.RoleMenu do
  use Ecto.Schema

  schema "role_menu" do
    belongs_to :role, Demo.Management.Role
    belongs_to :menu, Demo.Management.Menu

    timestamps(type: :utc_datetime)
  end

end
