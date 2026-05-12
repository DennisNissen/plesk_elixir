defmodule Plesk.API.Databases do
  @moduledoc "Database management (`/api/v2/databases`)."

  alias Plesk.{Client, Database, Decoder, Error, Request}

  @doc """
  List databases.

  ## Options
    * `:domain_id` — filter to a single subscription/domain.
  """
  @spec list(Client.t(), keyword()) :: {:ok, [Database.t()]} | {:error, Error.t()}
  def list(%Client{} = client, opts \\ []) do
    query =
      case Keyword.fetch(opts, :domain_id) do
        {:ok, id} -> [{"domain_id", id}]
        :error -> nil
      end

    with {:ok, payload} <- Request.rest(client, :get, "/databases", query: query) do
      {:ok, Decoder.cast_list(payload, Database)}
    end
  end

  @doc "Fetch a database by id."
  @spec get(Client.t(), non_neg_integer()) :: {:ok, Database.t()} | {:error, Error.t()}
  def get(%Client{} = client, id) when is_integer(id) do
    with {:ok, payload} <- Request.rest(client, :get, "/databases/#{id}") do
      {:ok, Decoder.cast(payload, Database)}
    end
  end

  @doc "Create a database."
  @spec create(Client.t(), map()) :: {:ok, Database.t()} | {:error, Error.t()}
  def create(%Client{} = client, attrs) when is_map(attrs) do
    with {:ok, payload} <- Request.rest(client, :post, "/databases", body: attrs) do
      {:ok, Decoder.cast(payload, Database)}
    end
  end

  @doc "Delete a database."
  @spec delete(Client.t(), non_neg_integer()) :: :ok | {:error, Error.t()}
  def delete(%Client{} = client, id) when is_integer(id) do
    case Request.rest(client, :delete, "/databases/#{id}") do
      {:ok, _} -> :ok
      {:error, _} = e -> e
    end
  end
end
