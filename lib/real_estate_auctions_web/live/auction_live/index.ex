defmodule RealEstateAuctionsWeb.AuctionLive.Index do
  use RealEstateAuctionsWeb, :live_view

  alias RealEstateAuctions.Dashboard
  alias RealEstateAuctions.{Auction}

  @impl true
  def mount(_params, _session, socket) do
    {:ok, stream(socket, :auctions, Dashboard.list_auctions())}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    socket
    |> assign(:page_title, "Edit Auction")
    |> assign(:auction, Dashboard.get_auction!(id))
  end

  defp apply_action(socket, :new, _params) do
    socket
    |> assign(:page_title, "New Auction")
    |> assign(:auction, %Auction{})
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, "Listing Auctions")
    |> assign(:auction, nil)
  end

  @impl true
  def handle_info({RealEstateAuctionsWeb.AuctionLive.FormComponent, {:saved, auction}}, socket) do
    {:noreply, stream_insert(socket, :auctions, auction)}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    auction = Dashboard.get_auction!(id)
    {:ok, _} = Dashboard.delete_auction(auction)

    {:noreply, stream_delete(socket, :auctions, auction)}
  end
end
