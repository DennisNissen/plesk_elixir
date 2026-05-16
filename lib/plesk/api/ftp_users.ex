defmodule Plesk.API.FTPUsers do
  @moduledoc "FTP user management (`/api/v2/ftpusers`)."

  alias Plesk.{Client, Decoder, Error, FTPUser, Request}

  @doc """
  List FTP users.

  ## Options
    * `:domain` — filter by domain name.
    * `:name`   — filter by FTP user name.
  """
  @spec list(Client.t(), keyword()) :: {:ok, [FTPUser.t()]} | {:error, Error.t()}
  def list(%Client{} = client, opts \\ []) do
    query =
      []
      |> append_if(opts, :name)
      |> append_if(opts, :domain)
      |> case do
        [] -> nil
        list -> list
      end

    with {:ok, payload} <- Request.rest(client, :get, "/ftpusers", query: query) do
      {:ok, Decoder.cast_list(payload, FTPUser)}
    end
  end

  defp append_if(query, opts, key) do
    case Keyword.fetch(opts, key) do
      {:ok, value} -> query ++ [{Atom.to_string(key), value}]
      :error -> query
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
    Request.delete_ok(client, "/ftpusers/" <> name)
  end
end
