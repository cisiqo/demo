defmodule Demo.Management.UserPermissions do
  use Ecto.Schema

  schema "user_permissions" do
    belongs_to :user, Demo.Accounts.User
    belongs_to :permission, Demo.Management.Permission

    timestamps(type: :utc_datetime)
  end

end
