defmodule RealEstateAuctions.DashboardFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `RealEstateAuctions.Dashboard` context.
  """

  @doc """
  Generate a auction.
  """
  def auction_fixture(attrs \\ %{}) do
    {:ok, auction} =
      attrs
      |> Enum.into(%{
        number: "some number"
      })
      |> RealEstateAuctions.Dashboard.create_auction()

    auction
  end
end
