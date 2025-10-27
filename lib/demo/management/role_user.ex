defmodule Demo.Management.RoleUser do
  use Ecto.Schema

  schema "role_user" do
    belongs_to :role, Demo.Management.Role
    belongs_to :user, Demo.Accounts.User

    timestamps(type: :utc_datetime)
  end

end
