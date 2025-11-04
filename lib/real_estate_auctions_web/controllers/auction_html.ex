defmodule RealEstateAuctionsWeb.AuctionHTML do
  @moduledoc """
  This module contains pages rendered by AuctionController.

  See the `auction_html` directory for all templates available.
  """
  use RealEstateAuctionsWeb, :html

  embed_templates "auction_html/*"
end
