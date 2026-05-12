defmodule Plesk.API.DBUsers do
  @moduledoc "Database user management (`/api/v2/dbusers`)."

  alias Plesk.{Client, DBUser, Decoder, Error, Request}

  @doc "List database users; pass `:database_id` to scope to one DB."
  @spec list(Client.t(), keyword()) :: {:ok, [DBUser.t()]} | {:error, Error.t()}
  def list(%Client{} = client, opts \\ []) do
    query =
      case Keyword.fetch(opts, :database_id) do
        {:ok, id} -> [{"database_id", id}]
        :error -> nil
      end

    with {:ok, payload} <- Request.rest(client, :get, "/dbusers", query: query) do
      {:ok, Decoder.cast_list(payload, DBUser)}
    end
  end

  @doc "Fetch a single DB user by id."
  @spec get(Client.t(), non_neg_integer()) :: {:ok, DBUser.t()} | {:error, Error.t()}
  def get(%Client{} = client, id) when is_integer(id) do
    with {:ok, payload} <- Request.rest(client, :get, "/dbusers/#{id}") do
      {:ok, Decoder.cast(payload, DBUser)}
    end
  end

  @doc "Create a DB user."
  @spec create(Client.t(), map()) :: {:ok, DBUser.t()} | {:error, Error.t()}
  def create(%Client{} = client, attrs) when is_map(attrs) do
    with {:ok, payload} <- Request.rest(client, :post, "/dbusers", body: attrs) do
      {:ok, Decoder.cast(payload, DBUser)}
    end
  end

  @doc "Update a DB user."
  @spec update(Client.t(), non_neg_integer(), map()) :: {:ok, DBUser.t()} | {:error, Error.t()}
  def update(%Client{} = client, id, attrs) when is_integer(id) and is_map(attrs) do
    with {:ok, payload} <- Request.rest(client, :put, "/dbusers/#{id}", body: attrs) do
      {:ok, Decoder.cast(payload, DBUser)}
    end
  end

  @doc "Delete a DB user."
  @spec delete(Client.t(), non_neg_integer()) :: :ok | {:error, Error.t()}
  def delete(%Client{} = client, id) when is_integer(id) do
    case Request.rest(client, :delete, "/dbusers/#{id}") do
      {:ok, _} -> :ok
      {:error, _} = e -> e
    end
  end
end
