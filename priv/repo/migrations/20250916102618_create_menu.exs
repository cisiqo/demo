defmodule Demo.Repo.Migrations.CreateMenu do
  use Ecto.Migration

  def change do
    create table(:menu) do
      add :parent_id, references(:menu, on_delete: :delete_all)
      add :title, :string
      add :icon, :string
      add :uri, :string
      add :permission_id, references(:permissions)
      add :order, :integer, default: 0

      timestamps(type: :utc_datetime)
    end

    create unique_index(:menu, [:title, :uri])

  end
end
