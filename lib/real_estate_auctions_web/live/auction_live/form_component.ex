defmodule RealEstateAuctionsWeb.AuctionLive.FormComponent do
  use RealEstateAuctionsWeb, :live_component

  alias RealEstateAuctions.Dashboard

  @impl true
  def render(assigns) do
    ~H"""
    <div>
      <.header>
        <%= @title %>
        <:subtitle>Use this form to manage auction records in your database.</:subtitle>
      </.header>

      <.simple_form
        for={@form}
        id="auction-form"
        phx-target={@myself}
        phx-change="validate"
        phx-submit="save"
      >
        <.input field={@form[:number]} type="text" label="Number" />
        <:actions>
          <.button phx-disable-with="Saving...">Save Auction</.button>
        </:actions>
      </.simple_form>
    </div>
    """
  end

  @impl true
  def update(%{auction: auction} = assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn ->
       to_form(Dashboard.change_auction(auction))
     end)}
  end

  @impl true
  def handle_event("validate", %{"auction" => auction_params}, socket) do
    changeset = Dashboard.change_auction(socket.assigns.auction, auction_params)
    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"auction" => auction_params}, socket) do
    save_auction(socket, socket.assigns.action, auction_params)
  end

  defp save_auction(socket, :edit, auction_params) do
    case Dashboard.update_auction(socket.assigns.auction, auction_params) do
      {:ok, auction} ->
        notify_parent({:saved, auction})

        {:noreply,
         socket
         |> put_flash(:info, "Auction updated successfully")
         |> push_patch(to: socket.assigns.patch)}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_auction(socket, :new, auction_params) do
    case Dashboard.create_auction(auction_params) do
      {:ok, auction} ->
        notify_parent({:saved, auction})

        {:noreply,
         socket
         |> put_flash(:info, "Auction created successfully")
         |> push_patch(to: socket.assigns.patch)}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp notify_parent(msg), do: send(self(), {__MODULE__, msg})
end
