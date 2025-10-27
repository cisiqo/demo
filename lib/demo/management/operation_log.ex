defmodule Demo.Management.OperationLog do
  use Ecto.Schema
  import Ecto.Changeset

  schema "operation_log" do
    field :user_id, :integer
    field :path, :string
    field :method, :string
    field :params, :map
    field :ip, :string

    belongs_to :user, Demo.Accounts.User, define_field: false

    timestamps(type: :utc_datetime)
  end

  def changeset(log, attrs) do
    log
    |> cast(attrs, [:user_id, :path, :method, :params, :ip])
  end
end
