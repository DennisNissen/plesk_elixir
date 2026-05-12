defmodule Plesk.API.FTPUsers do
  @moduledoc "FTP user management (`/api/v2/ftpusers`)."

  alias Plesk.{Client, Decoder, Error, FTPUser, Request}

  @doc "List FTP users."
  @spec list(Client.t(), keyword()) :: {:ok, [FTPUser.t()]} | {:error, Error.t()}
  def list(%Client{} = client, opts \\ []) do
    query =
      case Keyword.fetch(opts, :domain) do
        {:ok, d} -> [{"domain", d}]
        :error -> nil
      end

    with {:ok, payload} <- Request.rest(client, :get, "/ftpusers", query: query) do
      {:ok, Decoder.cast_list(payload, FTPUser)}
    end
  end

  @doc "Fetch a single FTP user by name."
  @spec get(Client.t(), String.t()) :: {:ok, FTPUser.t()} | {:error, Error.t()}
  def get(%Client{} = client, name) when is_binary(name) do
    with {:ok, payload} <- Request.rest(client, :get, "/ftpusers/" <> name) do
      {:ok, Decoder.cast(payload, FTPUser)}
    end
  end

  @doc "Create an FTP user."
  @spec create(Client.t(), map()) :: {:ok, FTPUser.t()} | {:error, Error.t()}
  def create(%Client{} = client, attrs) when is_map(attrs) do
    with {:ok, payload} <- Request.rest(client, :post, "/ftpusers", body: attrs) do
      {:ok, Decoder.cast(payload, FTPUser)}
    end
  end

  @doc "Update an FTP user."
  @spec update(Client.t(), String.t(), map()) :: {:ok, FTPUser.t()} | {:error, Error.t()}
  def update(%Client{} = client, name, attrs) when is_binary(name) and is_map(attrs) do
    with {:ok, payload} <- Request.rest(client, :put, "/ftpusers/" <> name, body: attrs) do
      {:ok, Decoder.cast(payload, FTPUser)}
    end
  end

  @doc "Delete an FTP user."
  @spec delete(Client.t(), String.t()) :: :ok | {:error, Error.t()}
  def delete(%Client{} = client, name) when is_binary(name) do
    case Request.rest(client, :delete, "/ftpusers/" <> name) do
      {:ok, _} -> :ok
      {:error, _} = e -> e
    end
  end
end
