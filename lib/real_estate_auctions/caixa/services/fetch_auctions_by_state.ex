defmodule RealEstateAuctions.Caixa.Services.FetchAuctionsByState do
  require Logger
  alias RealEstateAuctions.Caixa.{ApiClient, HTMLParser}
  alias RealEstateAuctions.{FileUtils}

  def call(state) do
    ApiClient.cities_html_by_state(state)
    |> handle_cities_html_api_client_result(state)
  end

  defp handle_cities_html_api_client_result({:ok, cities_html_body}, state) do
    city_names_and_codes = HTMLParser.get_cities_list(cities_html_body)

    city_names_and_codes
    |> Enum.each(fn [city_name, city_code] ->
      ApiClient.auction_numbers_html_by_state_and_city_code(state, city_code)
      |> handle_auction_numbers_html_api_client_result(state)
    end)
  end
  defp handle_cities_html_api_client_result({:error, reason}, state) do
    Logger.warning("Error requesting cities_html for state: #{state}")
    FileUtils.log_error_in_file("#{__MODULE__} - handle_cities_html_api_client_result/1 - state: #{state} - #{reason}")
  end

  defp handle_auction_numbers_html_api_client_result({:ok, auction_numbers_html_body}, state) do
    auction_numbers_list_per_page = HTMLParser.get_auction_numbers(auction_numbers_html_body)

    auction_numbers_list_per_page
    |> Enum.map(fn auction_numbers_string ->
      ApiClient.auction_list_html_by_auction_numbers(auction_numbers_string)
      |> handle_auction_list_html_api_client_result(state)
    end)
  end
  defp handle_auction_numbers_html_api_client_result({:error, reason}, state) do
    Logger.warning("Error requesting auction_numbers_html for state: #{state}")
    FileUtils.log_error_in_file("#{__MODULE__} - handle_auction_numbers_html_api_client_result/1 - state: #{state} - #{reason}")
  end

  defp handle_auction_list_html_api_client_result({:ok, auction_list_html_body}, state) do
    IO.puts "=================================#{state}=============================================="
    HTMLParser.get_auction_numbers(auction_list_html_body)
  end
  defp handle_auction_list_html_api_client_result({:error, reason}, state) do
    Logger.warning("Error requesting auction_list_html for state: #{state}")
    FileUtils.log_error_in_file("#{__MODULE__} - handle_auction_list_html_api_client_result/1 - state: #{state} - #{reason}")
  end

  # defp create_auctions(caixa_file) do
  #   parsed_auctions_list = CSVParser.get_auctions_list(caixa_file.csv_content)
  #   |> Enum.map(&(Auction.map_to_auction(&1, caixa_file.id)))

  #   # When there are duplicated/conflict records it will not raise errors due to
  #   # the "on_conflict: :nothing option"
  #   Enum.chunk_every(parsed_auctions_list, 1000)
  #   |> (fn(chuncked) -> Enum.map(chuncked, &(Repo.insert_all(Auction, &1, on_conflict: :nothing))) end).()
  # end
end
