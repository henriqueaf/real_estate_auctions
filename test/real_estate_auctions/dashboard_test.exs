defmodule RealEstateAuctions.DashboardTest do
  use RealEstateAuctions.DataCase

  alias RealEstateAuctions.Dashboard

  describe "auctions" do
    alias RealEstateAuctions.Dashboard.Auction

    import RealEstateAuctions.DashboardFixtures

    @invalid_attrs %{number: nil}

    test "list_auctions/0 returns all auctions" do
      auction = auction_fixture()
      assert Dashboard.list_auctions() == [auction]
    end

    test "get_auction!/1 returns the auction with given id" do
      auction = auction_fixture()
      assert Dashboard.get_auction!(auction.id) == auction
    end

    test "create_auction/1 with valid data creates a auction" do
      valid_attrs = %{number: "some number"}

      assert {:ok, %Auction{} = auction} = Dashboard.create_auction(valid_attrs)
      assert auction.number == "some number"
    end

    test "create_auction/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Dashboard.create_auction(@invalid_attrs)
    end

    test "update_auction/2 with valid data updates the auction" do
      auction = auction_fixture()
      update_attrs = %{number: "some updated number"}

      assert {:ok, %Auction{} = auction} = Dashboard.update_auction(auction, update_attrs)
      assert auction.number == "some updated number"
    end

    test "update_auction/2 with invalid data returns error changeset" do
      auction = auction_fixture()
      assert {:error, %Ecto.Changeset{}} = Dashboard.update_auction(auction, @invalid_attrs)
      assert auction == Dashboard.get_auction!(auction.id)
    end

    test "delete_auction/1 deletes the auction" do
      auction = auction_fixture()
      assert {:ok, %Auction{}} = Dashboard.delete_auction(auction)
      assert_raise Ecto.NoResultsError, fn -> Dashboard.get_auction!(auction.id) end
    end

    test "change_auction/1 returns a auction changeset" do
      auction = auction_fixture()
      assert %Ecto.Changeset{} = Dashboard.change_auction(auction)
    end
  end
end
