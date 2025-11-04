defmodule RealEstateAuctionsWeb.AuctionLiveTest do
  use RealEstateAuctionsWeb.ConnCase

  import Phoenix.LiveViewTest
  import RealEstateAuctions.DashboardFixtures

  @create_attrs %{number: "some number"}
  @update_attrs %{number: "some updated number"}
  @invalid_attrs %{number: nil}

  defp create_auction(_) do
    auction = auction_fixture()
    %{auction: auction}
  end

  describe "Index" do
    setup [:create_auction]

    test "lists all auctions", %{conn: conn, auction: auction} do
      {:ok, _index_live, html} = live(conn, ~p"/auctions")

      assert html =~ "Listing Auctions"
      assert html =~ auction.number
    end

    test "saves new auction", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/auctions")

      assert index_live |> element("a", "New Auction") |> render_click() =~
               "New Auction"

      assert_patch(index_live, ~p"/auctions/new")

      assert index_live
             |> form("#auction-form", auction: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert index_live
             |> form("#auction-form", auction: @create_attrs)
             |> render_submit()

      assert_patch(index_live, ~p"/auctions")

      html = render(index_live)
      assert html =~ "Auction created successfully"
      assert html =~ "some number"
    end

    test "updates auction in listing", %{conn: conn, auction: auction} do
      {:ok, index_live, _html} = live(conn, ~p"/auctions")

      assert index_live |> element("#auctions-#{auction.id} a", "Edit") |> render_click() =~
               "Edit Auction"

      assert_patch(index_live, ~p"/auctions/#{auction}/edit")

      assert index_live
             |> form("#auction-form", auction: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert index_live
             |> form("#auction-form", auction: @update_attrs)
             |> render_submit()

      assert_patch(index_live, ~p"/auctions")

      html = render(index_live)
      assert html =~ "Auction updated successfully"
      assert html =~ "some updated number"
    end

    test "deletes auction in listing", %{conn: conn, auction: auction} do
      {:ok, index_live, _html} = live(conn, ~p"/auctions")

      assert index_live |> element("#auctions-#{auction.id} a", "Delete") |> render_click()
      refute has_element?(index_live, "#auctions-#{auction.id}")
    end
  end

  describe "Show" do
    setup [:create_auction]

    test "displays auction", %{conn: conn, auction: auction} do
      {:ok, _show_live, html} = live(conn, ~p"/auctions/#{auction}")

      assert html =~ "Show Auction"
      assert html =~ auction.number
    end

    test "updates auction within modal", %{conn: conn, auction: auction} do
      {:ok, show_live, _html} = live(conn, ~p"/auctions/#{auction}")

      assert show_live |> element("a", "Edit") |> render_click() =~
               "Edit Auction"

      assert_patch(show_live, ~p"/auctions/#{auction}/show/edit")

      assert show_live
             |> form("#auction-form", auction: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert show_live
             |> form("#auction-form", auction: @update_attrs)
             |> render_submit()

      assert_patch(show_live, ~p"/auctions/#{auction}")

      html = render(show_live)
      assert html =~ "Auction updated successfully"
      assert html =~ "some updated number"
    end
  end
end
