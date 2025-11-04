defmodule RealEstateAuctions.Repo.Migrations.CreateCities do
  use Ecto.Migration
  @disable_ddl_transaction true
  @disable_migration_lock true

  def change do
    create table(:cities) do
      add :name, :string
      add :code, :string
      add :state, :string

      timestamps(type: :utc_datetime)
    end

    create unique_index(:cities, [:name, :code, :state], concurrently: true)
  end
end
