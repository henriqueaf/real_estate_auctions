defmodule RealEstateAuctionsWeb.AuctionController do
  use RealEstateAuctionsWeb, :controller

  import Ecto.Query
  alias RealEstateAuctions.{Repo, Auction}

  def index(conn, _params) do
    auctions = from(a in Auction, limit: 10)
    |> Repo.all()

    render(conn, :index, auctions: auctions)
  end
end
