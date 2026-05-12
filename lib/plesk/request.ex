defmodule Plesk.Request do
  @moduledoc false
  # Low-level helpers used by every resource module. Not part of the public API.

  alias Plesk.{Client, Error}

  @rest_prefix "/api/v2"

  @type method :: :get | :post | :put | :patch | :delete
  @type opts :: [
          query: keyword() | map() | nil,
          body: term() | nil,
          headers: [{String.t(), String.t()}]
        ]

  @doc "Run a REST API v2 request. The path is joined under `/api/v2`."
  @spec rest(Client.t(), method(), String.t(), opts()) ::
          {:ok, term()} | {:error, Error.t()}
  def rest(%Client{} = client, method, path, opts \\ []) do
    request(client, method, @rest_prefix <> ensure_leading_slash(path), opts)
  end

  @doc "Run a request against an arbitrary path (e.g. legacy XML-API)."
  @spec request(Client.t(), method(), String.t(), opts()) ::
          {:ok, term()} | {:error, Error.t()}
  def request(%Client{} = client, method, path, opts) do
    body = Keyword.get(opts, :body)
    query = Keyword.get(opts, :query)
    extra_headers = Keyword.get(opts, :headers, [])

    {body_iodata, body_headers} = encode_body(body, extra_headers)

    headers =
      []
      |> put_auth_header(client.auth)
      |> Kernel.++([{"accept", "application/json"}])
      |> Kernel.++(body_headers)
      |> Kernel.++(extra_headers)

    req = %{
      method: method,
      url: client.base_url <> path,
      headers: headers,
      query: normalize_query(query),
      body: body_iodata
    }

    case client.adapter.request(client, req) do
      {:ok, %{status: status, body: rbody}} when status in 200..299 ->
        {:ok, rbody}

      {:ok, %{status: status, body: rbody}} ->
        {:error, Error.from_response(status, rbody)}

      {:error, reason} ->
        {:error, Error.transport(reason)}
    end
  end

  @doc """
  Build a query for endpoints that accept `:filter`, `:limit`, and `:offset`.

  `filter` is a keyword serialized as `filter[key]=value`; `:limit`/`:offset`
  pass through as themselves.
  """
  @spec build_list_query(keyword()) :: [{String.t(), term()}]
  def build_list_query(opts) when is_list(opts) do
    filters =
      opts
      |> Keyword.get(:filter, [])
      |> Enum.map(fn {k, v} -> {"filter[#{k}]", v} end)

    filters
    |> maybe_append(opts, :limit)
    |> maybe_append(opts, :offset)
  end

  @doc """
  Build a single-key query: `[{"key", value}]` if `key` is present in `opts`,
  otherwise `nil`. Used by list endpoints that take exactly one filter param.
  """
  @spec single_filter(keyword(), atom()) :: [{String.t(), term()}] | nil
  def single_filter(opts, key) when is_list(opts) and is_atom(key) do
    case Keyword.fetch(opts, key) do
      {:ok, value} -> [{Atom.to_string(key), value}]
      :error -> nil
    end
  end

  @doc """
  Run a DELETE and collapse a 2xx response to `:ok`. Used by every resource's
  `delete/2`.
  """
  @spec delete_ok(Client.t(), String.t()) :: :ok | {:error, Error.t()}
  def delete_ok(%Client{} = client, path) do
    case rest(client, :delete, path) do
      {:ok, _} -> :ok
      {:error, _} = err -> err
    end
  end

  defp maybe_append(query, opts, key) do
    case Keyword.fetch(opts, key) do
      {:ok, value} -> query ++ [{Atom.to_string(key), value}]
      :error -> query
    end
  end

  defp ensure_leading_slash("/" <> _ = p), do: p
  defp ensure_leading_slash(p), do: "/" <> p

  defp normalize_query(nil), do: nil
  defp normalize_query([]), do: nil
  defp normalize_query(q) when is_map(q), do: Map.to_list(q)
  defp normalize_query(q) when is_list(q), do: q

  defp encode_body(nil, _headers), do: {nil, []}

  defp encode_body({:raw, iodata, content_type}, _h),
    do: {iodata, [{"content-type", content_type}]}

  defp encode_body(body, headers) when is_map(body) or is_list(body) do
    # If the caller has set their own content-type, assume they've also
    # encoded the body and pass it through unchanged.
    if has_header?(headers, "content-type") do
      {body, []}
    else
      {Jason.encode_to_iodata!(body), [{"content-type", "application/json"}]}
    end
  end

  defp encode_body(body, _headers) when is_binary(body), do: {body, []}

  defp has_header?(headers, name) do
    Enum.any?(headers, fn {k, _} -> String.downcase(k) == name end)
  end

  defp put_auth_header(headers, {:api_key, key}),
    do: [{"x-api-key", key} | headers]

  defp put_auth_header(headers, {:basic, user, pass}) do
    encoded = Base.encode64("#{user}:#{pass}")
    [{"authorization", "Basic " <> encoded} | headers]
  end

  # XML-API authentication uses HTTP_AUTH_LOGIN/PASSWD or KEY; the resource
  # module decides which header to set based on `client.auth`.
  defp put_auth_header(headers, {:xml_secret, _key}), do: headers
end
