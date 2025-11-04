defmodule RealEstateAuctions.City do
  use Ecto.Schema
  import Ecto.Changeset

  @required_fields [:name, :code, :state]

  schema "cities" do
    field :code, :string
    field :name, :string
    field :state, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(city, attrs) do
    city
    |> cast(attrs, @required_fields)
    |> validate_required(@required_fields)
    |> unique_constraint([:code, :name, :state])
  end
end
