defmodule Plesk.HTTP.Req do
  @moduledoc """
  Default HTTP adapter backed by [`Req`](https://hex.pm/packages/req).

  Honors `client.adapter_opts` (merged into the `Req` request) so callers can
  inject `Req.Test` plugs without subclassing the adapter. For tests, set:

      Plesk.Client.new(
        base_url: "http://localhost",
        api_key: "x",
        adapter_opts: [plug: {Req.Test, MyStub}]
      )
  """

  @behaviour Plesk.HTTP

  @impl true
  def request(client, %{method: method, url: url, headers: headers, query: query, body: body}) do
    base_opts = [
      method: method,
      url: url,
      headers: headers,
      receive_timeout: client.receive_timeout,
      decode_body: true
    ]

    opts =
      base_opts
      |> maybe_put(:params, query)
      |> maybe_put(:body, body)
      |> maybe_put(:connect_options, ssl_opts(client.ssl))
      |> Keyword.merge(client.adapter_opts)

    case Req.request(opts) do
      {:ok, %Req.Response{status: status, headers: hdrs, body: rbody}} ->
        {:ok, %{status: status, headers: normalize_headers(hdrs), body: rbody}}

      {:error, exception} ->
        {:error, exception}
    end
  end

  defp maybe_put(opts, _key, nil), do: opts
  defp maybe_put(opts, _key, []), do: opts
  defp maybe_put(opts, key, value), do: Keyword.put(opts, key, value)

  defp ssl_opts([]), do: nil
  defp ssl_opts(ssl) when is_list(ssl), do: [transport_opts: ssl]

  # Req returns headers as a map of lists in newer versions; normalize to list-of-tuples.
  defp normalize_headers(headers) when is_map(headers) do
    for {k, vs} <- headers, v <- List.wrap(vs), do: {k, v}
  end

  defp normalize_headers(headers) when is_list(headers), do: headers
end
