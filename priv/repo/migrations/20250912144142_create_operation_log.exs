defmodule Demo.Repo.Migrations.CreateOperationLog do
  use Ecto.Migration

  def change do
    create table(:operation_log) do
      add :user_id, references(:users, on_delete: :delete_all), null: false
      add :path, :string
      add :method, :string
      add :params, :map
      add :ip, :string

      timestamps(type: :utc_datetime)
    end

    create index(:operation_log, [:user_id])

  end
end
