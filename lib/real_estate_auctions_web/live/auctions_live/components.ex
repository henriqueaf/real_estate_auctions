defmodule RealEstateAuctionsWeb.AuctionsLive.Components do
  # use RealEstateAuctionsWeb, :html
  use Phoenix.Component

  embed_templates "components/*"

  def auctions_list(assigns) do
    ~H"""
    <.auctions_list />
    """
  end

  def auction_card(assigns) do
    ~H"""
    <.auction_card />
    """
  end
end
