defmodule Demo.Repo.Migrations.CreateRoleMenu do
  use Ecto.Migration

  def change do
    create table(:role_menu) do
      add :role_id, references(:roles, on_delete: :delete_all), null: false
      add :menu_id, references(:menu, on_delete: :delete_all), null: false
      timestamps(type: :utc_datetime)
    end

    create unique_index(:role_menu, [:role_id, :menu_id])

  end
end
