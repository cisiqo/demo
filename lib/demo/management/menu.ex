defmodule Demo.Management.Menu do
  use Ecto.Schema
  import Ecto.Changeset

  schema "menu" do
    field :parent_id, :integer
    field :title, :string
    field :icon, :string
    field :uri, :string
    field :permission_id, :integer
    field :order, :integer

    belongs_to :parent, Demo.Management.Menu,
      foreign_key: :parent_id,
      references: :id,
      define_field: false

    has_many :children, Demo.Management.Menu,
      foreign_key: :parent_id,
      references: :id

    many_to_many :roles, Demo.Management.Role,
      join_through: Demo.Management.RoleMenu,
      on_replace: :delete

    belongs_to :permission, Demo.Management.Permission,
      define_field: false

    timestamps(type: :utc_datetime)
  end

  def changeset(menu, attrs) do
    menu
    |> cast(attrs, [:parent_id, :title, :icon, :uri, :permission_id, :order])
    |> validate_required([:title])
    |> unique_constraint([:title, :uri], title: :menu_title_uri_index)
  end

  def update_role(menu, role) do
    menu
    |> put_assoc(:roles, role)
  end

end
