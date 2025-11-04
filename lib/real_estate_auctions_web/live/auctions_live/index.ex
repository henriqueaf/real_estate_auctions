defmodule RealEstateAuctionsWeb.AuctionsLive.Index do
  use RealEstateAuctionsWeb, :live_view
  alias RealEstateAuctionsWeb.AuctionsLive.Components
  alias RealEstateAuctions.{Auction, Repo}

  import Ecto.Query, only: [from: 2]

  def render(assigns) do
    ~H"""
    <Components.auctions_list auctions={@auctions} />
    """
  end

  def mount(_params, _session, socket) do
    auctions_registries = from(a in Auction, limit: 10)
    |> Repo.all()

    {:ok, assign(socket, :auctions, auctions_registries)}
  end

  def handle_event("load_more", _params, socket) do
    auctions_registries = from(a in Auction, limit: 20)
    |> Repo.all()

    {:noreply, assign(socket, :auctions, auctions_registries)}
  end
end
