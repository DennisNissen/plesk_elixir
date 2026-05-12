defmodule Plesk.API.Clients do
  @moduledoc "Customer / user account management (`/api/v2/clients`)."

  alias Plesk.{Client, Customer, Decoder, Error, Request}

  @doc """
  List customers, optionally filtered.

  ## Options
    * `:filter` — keyword passed as `filter[name]=...` etc.
    * `:limit`, `:offset` — pagination.
  """
  @spec list(Client.t(), keyword()) :: {:ok, [Customer.t()]} | {:error, Error.t()}
  def list(%Client{} = client, opts \\ []) do
    with {:ok, payload} <- Request.rest(client, :get, "/clients", query: build_query(opts)) do
      {:ok, Decoder.cast_list(payload, Customer)}
    end
  end

  @doc "Fetch a single customer by numeric id."
  @spec get(Client.t(), non_neg_integer()) :: {:ok, Customer.t()} | {:error, Error.t()}
  def get(%Client{} = client, id) when is_integer(id) do
    with {:ok, payload} <- Request.rest(client, :get, "/clients/#{id}") do
      {:ok, Decoder.cast(payload, Customer)}
    end
  end

  @doc "Create a customer. `attrs` must include `name`, `login`, `password`."
  @spec create(Client.t(), map()) :: {:ok, Customer.t()} | {:error, Error.t()}
  def create(%Client{} = client, attrs) when is_map(attrs) do
    with {:ok, payload} <- Request.rest(client, :post, "/clients", body: attrs) do
      {:ok, Decoder.cast(payload, Customer)}
    end
  end

  @doc "Update an existing customer."
  @spec update(Client.t(), non_neg_integer(), map()) :: {:ok, Customer.t()} | {:error, Error.t()}
  def update(%Client{} = client, id, attrs) when is_integer(id) and is_map(attrs) do
    with {:ok, payload} <- Request.rest(client, :put, "/clients/#{id}", body: attrs) do
      {:ok, Decoder.cast(payload, Customer)}
    end
  end

  @doc "Delete a customer."
  @spec delete(Client.t(), non_neg_integer()) :: :ok | {:error, Error.t()}
  def delete(%Client{} = client, id) when is_integer(id) do
    case Request.rest(client, :delete, "/clients/#{id}") do
      {:ok, _} -> :ok
      {:error, _} = e -> e
    end
  end

  defp build_query(opts) do
    query =
      opts
      |> Keyword.get(:filter, [])
      |> Enum.map(fn {k, v} -> {"filter[#{k}]", v} end)

    query
    |> maybe_put_query(:limit, opts)
    |> maybe_put_query(:offset, opts)
  end

  defp maybe_put_query(query, key, opts) do
    case Keyword.fetch(opts, key) do
      {:ok, value} -> query ++ [{Atom.to_string(key), value}]
      :error -> query
    end
  end
end
