defmodule Demo.Repo.Migrations.CreatePermissions do
  use Ecto.Migration

  def change do
    create table(:permissions) do
      add :name, :string
      add :slug, :string
      add :http_method, :string
      add :http_path, :string

      timestamps(type: :utc_datetime)
    end

    create unique_index(:permissions, [:name, :slug])
  end
end
