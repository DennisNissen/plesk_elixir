defmodule Plesk.XML do
  @moduledoc """
  Minimal client for the legacy XML-API (`/enterprise/control/agent.php`).

  Use this only for operations not yet covered by the REST API. The function
  takes a fully-formed packet as an iodata `<packet>...</packet>` document and
  returns the parsed response as a nested map for easy pattern matching.

  ## Example

      iex> packet = ~s(<packet><server><get><stat/></get></server></packet>)
      iex> Plesk.XML.request(client, packet)
      {:ok, %{"packet" => %{"server" => %{"get" => %{"result" => ...}}}}}
  """

  alias Plesk.{Client, Error, Request}

  @path "/enterprise/control/agent.php"

  @doc "POST an XML packet to the legacy XML-API endpoint."
  @spec request(Client.t(), iodata()) :: {:ok, map()} | {:error, Error.t()}
  def request(%Client{} = client, packet) do
    headers =
      [{"content-type", "text/xml"}, {"accept", "text/xml"}]
      |> add_legacy_auth(client.auth)

    case Request.request(client, :post, @path,
           body: {:raw, packet, "text/xml"},
           headers: headers
         ) do
      {:ok, body} when is_binary(body) -> {:ok, parse(body)}
      {:ok, other} -> {:ok, other}
      {:error, _} = err -> err
    end
  end

  defp add_legacy_auth(headers, {:basic, user, pass}) do
    [{"http_auth_login", user}, {"http_auth_passwd", pass} | headers]
  end

  defp add_legacy_auth(headers, {:xml_secret, key}) do
    [{"key", key} | headers]
  end

  # API keys (X-API-Key) are not supported by the legacy XML-API; surface a
  # clear error rather than silently 401ing.
  defp add_legacy_auth(_headers, {:api_key, _}) do
    raise ArgumentError,
          "The legacy XML-API does not accept :api_key auth. " <>
            "Use basic credentials or :xml_secret instead."
  end

  # Naive but dependency-free XML → map decoder built on :xmerl. Plesk
  # responses are well-formed and shallow; users that need full XPath should
  # parse the raw body themselves.
  defp parse(xml) when is_binary(xml) do
    {doc, _} = :xmerl_scan.string(String.to_charlist(xml), space: :normalize)
    %{element_name(doc) => element_to_map(doc)}
  end

  defp element_name({:xmlElement, name, _, _, _, _, _, _, _, _, _, _}),
    do: to_string(name)

  defp element_to_map({:xmlElement, _, _, _, _, _, _, _, children, _, _, _}) do
    children
    |> Enum.reduce(%{}, &accumulate_child/2)
    |> simplify()
  end

  defp accumulate_child({:xmlElement, name, _, _, _, _, _, _, _, _, _, _} = el, acc) do
    key = to_string(name)
    value = element_to_map(el)
    Map.update(acc, key, value, &merge_value(&1, value))
  end

  defp accumulate_child({:xmlText, _, _, _, value, _}, acc) do
    text = value |> to_string() |> String.trim()
    if text == "", do: acc, else: Map.update(acc, "#text", text, &(&1 <> text))
  end

  defp accumulate_child(_other, acc), do: acc

  # If the element has no children, drop the empty map for a tidier shape.
  defp simplify(map) when map_size(map) == 0, do: nil
  defp simplify(%{"#text" => text} = map) when map_size(map) == 1, do: text
  defp simplify(map), do: map

  defp merge_value(existing, new) when is_list(existing), do: existing ++ [new]
  defp merge_value(existing, new), do: [existing, new]
end
