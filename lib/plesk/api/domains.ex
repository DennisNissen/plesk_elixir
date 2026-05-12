defmodule Plesk.API.Domains do
  @moduledoc "Domain / webspace management (`/api/v2/domains`)."

  alias Plesk.{Client, Decoder, Domain, Error, Request}

  @doc """
  List domains.

  ## Options
    * `:filter` — keyword passed as `filter[name]=...` etc.
    * `:limit`, `:offset` — pagination.
  """
  @spec list(Client.t(), keyword()) :: {:ok, [Domain.t()]} | {:error, Error.t()}
  def list(%Client{} = client, opts \\ []) do
    with {:ok, payload} <-
           Request.rest(client, :get, "/domains", query: Request.build_list_query(opts)) do
      {:ok, Decoder.cast_list(payload, Domain)}
    end
  end

  @doc "Fetch a single domain by id."
  @spec get(Client.t(), non_neg_integer()) :: {:ok, Domain.t()} | {:error, Error.t()}
  def get(%Client{} = client, id) when is_integer(id) do
    with {:ok, payload} <- Request.rest(client, :get, "/domains/#{id}") do
      {:ok, Decoder.cast(payload, Domain)}
    end
  end

  @doc """
  Create a domain or webspace.

  Minimal `attrs`:

      %{
        name: "example.com",
        hosting_type: "virtual",
        owner_client: %{login: "customer"},
        ip_addresses: ["203.0.113.10"],
        plan_name: "Basic"
      }
  """
  @spec create(Client.t(), map()) :: {:ok, Domain.t()} | {:error, Error.t()}
  def create(%Client{} = client, attrs) when is_map(attrs) do
    with {:ok, payload} <- Request.rest(client, :post, "/domains", body: attrs) do
      {:ok, Decoder.cast(payload, Domain)}
    end
  end

  @doc "Update a domain."
  @spec update(Client.t(), non_neg_integer(), map()) :: {:ok, Domain.t()} | {:error, Error.t()}
  def update(%Client{} = client, id, attrs) when is_integer(id) and is_map(attrs) do
    with {:ok, payload} <- Request.rest(client, :put, "/domains/#{id}", body: attrs) do
      {:ok, Decoder.cast(payload, Domain)}
    end
  end

  @doc "Delete a domain."
  @spec delete(Client.t(), non_neg_integer()) :: :ok | {:error, Error.t()}
  def delete(%Client{} = client, id) when is_integer(id) do
    Request.delete_ok(client, "/domains/#{id}")
  end

  @doc "Return the server status of a domain (started, stopped, suspended)."
  @spec status(Client.t(), non_neg_integer()) :: {:ok, map()} | {:error, Error.t()}
  def status(%Client{} = client, id) when is_integer(id) do
    Request.rest(client, :get, "/domains/#{id}/status")
  end
end
