file_path = "/real_estate_auctions/tmp/caixa_lista_CE_01112024_232455-0300.csv"

####################### Decode de arquivo CSV #######################
{:ok, file} = File.open(file_path, [:read, :binary])

# file |> IO.stream(:line) |> CSV.decode!(separator: ?;, field_transform: &String.trim/1) |> Stream.each(&IO.puts/1) |> Stream.run
file |> IO.stream(:line) |> CSV.decode!(separator: ?;, field_transform: &String.trim/1) |> Enum.to_list

File.close(file)

####################### Decode de conteúdo de CSV (dado na memória ao invés de dentro de um arquivo) ###############
file_content = File.read!(file_path)

{:ok, stream} = file_content |> StringIO.open([encoding: :unicode])

stream |> IO.binstream(:line) |> CSV.decode!(separator: ?;, field_transform: &String.trim/1) |> Enum.take(2) # isso lê o conteúdo da string mas mostra <<23, 33, 44, 55...>> quando não consegue decodificar caractere

StringIO.close(stream)

file_content |> String.chunk(:valid) # => cria uma lista de cada caractere individual e quando não for possível decodificar em unicode (utf-8) o caractere aparece na sua representação binária(code point) tipo: <<243>> (representação do caractere 'ó')
String.to_charlist("ó") # => [243]
<<243::utf8>> # => ó

def raw_binary_to_string(raw) do
  codepoints = String.codepoints(raw)
  Enum.reduce(codepoints,
    fn(w, result) ->
      cond do
        String.valid?(w) ->
          result <> w
        true ->
          <<parsed::8>> = w
          result <> <<parsed::utf8>>
      end
    end
  )
end


List.to_string(:unicode.characters_to_list(file_content, :latin1)) # => tranforma os caracteres especiais corretamente para string.
List.to_string(:binary.bin_to_list(file_content)) # => essa função também funciona para transofmrar os caracteres especiais para string.



###################################################################################
file_path = "/real_estate_auctions/tmp/caixa_lista_CE_01112024_232455-0300.csv"
file_content = File.read!(file_path)

list = RealEstateAuctions.Caixa.CSVParser.get_auctions_list(file_content)
auction_attrs = Enum.at(list, 0)

RealEstateAuctions.Auctions.Create.call(auction_attrs)

###################################################################################
file_path = "/real_estate_auctions/tmp/caixa_lista_CE_01112024_232455-0300.csv"

file_content = File.read!(file_path)
generate_date = RealEstateAuctions.Caixa.CSVParser.get_generate_date(file_content)
state = :CE

RealEstateAuctions.CaixaFiles.Create.call(%{generate_date: generate_date, state: state, csv_content: file_content})

###################################################################################
alias RealEstateAuctions.Caixa.{CSVParser}
alias RealEstateAuctions.CaixaFiles.{Queries}
alias RealEstateAuctions.{Auction, Repo}

file_path = "/real_estate_auctions/tmp/caixa_lista_CE_04-11-2024-bkp.csv"
file_content = File.read!(file_path)
auctions_list = RealEstateAuctions.Caixa.CSVParser.get_auctions_list(file_content)
generate_date = CSVParser.get_generate_date(file_content)
state = :CE

Queries.exists?([generate_date: generate_date, state: state])
Queries.get_by([generate_date: generate_date, state: state])

# Queries.create_with_auctions(
#   %{generate_date: generate_date, state: state, csv_content: file_content},
#   auctions_list
# )

{:ok, caixa_file} = Queries.create(
  %{generate_date: generate_date, state: state, csv_content: file_content}
)
parsed_list = auctions_list |>
  Enum.map(
    &(struct(Auction, &1))
    |> Map.merge(%{state: state, inserted_at: DateTime.truncate(DateTime.utc_now, :second), updated_at: DateTime.truncate(DateTime.utc_now, :second), caixa_file_id: caixa_file.id})
    |> Map.drop([:__struct__, :__meta__, :caixa_file, :id])
  )

Repo.insert_all(Auction, parsed_list, on_conflict: :nothing)


######################################################################################################
########### Pesquisar imóveis por http requests e não mais por arquivos CSV ##########################
req_body = URI.encode_query(%{hdn_estado: "CE", hdn_cidade: 1377})

# Dessa forma dá erro no request e a página é direcionada pra verificar se vc é um robô
{:ok, response} = HTTPoison.post("https://venda-imoveis.caixa.gov.br/sistema/carregaPesquisaImoveis.asp", req_body, %{"Content-Type" => "application/x-www-form-urlencoded"})

# Dessa outra forma funciona sem ser redirecionado pois estamos setando os Headers corretos
{:ok, response} = HTTPoison.post("https://venda-imoveis.caixa.gov.br/sistema/carregaPesquisaImoveis.asp", req_body, %{"Content-Type" => "application/x-www-form-urlencoded; charset=UTF-8", "Origin" => "https://venda-imoveis.caixa.gov.br", "Referer" => "https://venda-imoveis.caixa.gov.br/sistema/busca-imovel.asp", "User-Agent" => "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.0.0 Safari/537.36", "x-requested-with" => "XMLHttpRequest"})
{:ok, response} = HTTPoison.post("https://venda-imoveis.caixa.gov.br/sistema/carregaPesquisaImoveis.asp", req_body, %{"Content-Type" => "application/x-www-form-urlencoded; charset=UTF-8", "Origin" => "https://venda-imoveis.caixa.gov.br", "User-Agent" => "Mozilla/5.0 (X11; Linux x86_64)"})

######################################################################################################

# Parsear HTML dos detalhes do leilão Caixa usando Floki:
{:ok, html} = RealEstateAuctions.Caixa.ApiClient.auction_details_page("https://venda-imoveis.caixa.gov.br/sistema/detalhe-imovel.asp?hdnOrigem=index&hdnimovel=10197066")
{:ok, document} = Floki.parse_document(html)

# Tipo do imóvel
# real_estate_type = Floki.find(document, ".content-wrapper.clearfix .content div:first-of-type span:nth-of-type(1) strong") |> Floki.text

# Matrícula do imóvel (span 3 ou 4)
# real_estate_registration = Floki.find(document, ".content-wrapper.clearfix .content div:first-of-type span:nth-of-type(3) strong") |> Floki.text
# real_estate_registration = Floki.find(document, ".content-wrapper.clearfix .content div:first-of-type span:nth-of-type(5) strong") |> Floki.text

# Inscrição imobiliária (IPTU) (span 6 ou 8)
# real_estate_inscription = Floki.find(document, ".content-wrapper.clearfix .content div:first-of-type span:nth-of-type(6) strong") |> Floki.text
# real_estate_inscription = Floki.find(document, ".content-wrapper.clearfix .content div:first-of-type span:nth-of-type(8) strong") |> Floki.text

# SRC path das imagens do imóvel
# real_estate_pictures_src = Floki.find(document, "#galeria-imagens .thumbnails img") |> Floki.attribute("src")
# => ["/fotos/F844440015676921.jpg", "/fotos/F844440015676922.jpg"]
# Para pegar uma foto basta botar algum desses SRC na URL da caixa: https://venda-imoveis.caixa.gov.br/fotos/F844440015676921.jpg

spans = Floki.find(document, "#dadosImovel .content-wrapper.clearfix .content div:first-of-type span")
Enum.map(spans, fn span ->
  case span do
    {"span", [], ["Tipo de imóvel: ", {"strong", [], [real_estate_type]}]} -> %{real_estate_type: real_estate_type}
    {"span", [], ["Matrícula(s): ", {"strong", [], [real_estate_registration]}]} -> %{real_estate_registration: real_estate_registration}
    {"span", [], ["Inscrição imobiliária: ", {"strong", [], [real_estate_inscription]}]} -> %{real_estate_inscription: real_estate_inscription}
    {"span", [], ["Averbação dos leilões negativos: ", {"strong", [], [registration_of_negative_auctions]}]} -> %{registration_of_negative_auctions: String.trim(registration_of_negative_auctions)}
    _ -> nil
  end
end) |> Enum.filter(&(!is_nil(&1)))


additional_info = Floki.find(document, "#dadosImovel .related-box p:last-child") |> Floki.text

result = List.first(Floki.find(document, "#dadosImovel .content-wrapper .form-set.no-bullets li a") |> Floki.attribute("onclick"))
link_download_notice = String.slice(result, 21..-3//1)
