defmodule RealEstateAuctions.Caixa.HTMLParser do
  @doc """
  Returns the city codes from state.
  It accepts an string in a HTML format (with html tags).

  ## Examples

    iex> RealEstateAuctions.Caixa.HTMLParser.get_generate_date("<option value='' selected>Selecione<br><option value='1152'>ABAIARA<br><option value='1186'>AQUIRAZ")
    ["1152", "1186"]

  """
  def get_cities_list(cities_html_body) when is_binary(cities_html_body) do
    cities_html_body
    |> parse_html()
    |> Enum.reject(&(Floki.attribute(&1, "value") |> List.first == ""))
    |> Enum.map(fn option ->
      %{
        city_name: Floki.text(option) |> String.trim(),
        city_code: Floki.attribute(option, "value") |> List.first()
      }
    end)
  end

  def get_auction_numbers(auctions_html_body) when is_binary(auctions_html_body) do
    auctions_html_body
    |> parse_html()
    |> get_auction_numbers_list_per_page()
  end

  def get_auction_list(auction_list_html_body) when is_binary(auction_list_html_body) do
    auction_list_html_body
    |> parse_html()
    |> Floki.find("ul li.group-block-item")
  end

  defp parse_html(html_body) do
    {:ok, document} = Floki.parse_document(html_body)

    document
  end

  defp get_auction_numbers_list_per_page(document) do
    document
    |> Floki.find("input")
    |> Enum.filter(fn input_document ->
      Floki.attribute(input_document, "id")
      |> List.first()
      |> String.contains?("hdnImov")
    end)
    |> Floki.attribute("value")
  end
end
