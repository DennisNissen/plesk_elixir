defmodule Plesk.API.Auth do
  @moduledoc """
  Authentication endpoints (`/api/v2/auth/...`).

  Use these to mint and revoke API keys. To create the first key, build a
  client with basic credentials and call `create_key/2`.
  """

  alias Plesk.{APIKey, Client, Decoder, Error, Request}

  @doc """
  Create an API key for the authenticated user.

      iex> Plesk.API.Auth.create_key(client) #=> {:ok, %Plesk.APIKey{key: "..."}}
  """
  @spec create_key(Client.t(), map()) :: {:ok, APIKey.t()} | {:error, Error.t()}
  def create_key(%Client{} = client, body \\ %{}) do
    with {:ok, payload} <- Request.rest(client, :post, "/auth/keys", body: body) do
      {:ok, Decoder.cast(payload, APIKey)}
    end
  end

  @doc "Revoke an API key."
  @spec delete_key(Client.t(), String.t()) :: :ok | {:error, Error.t()}
  def delete_key(%Client{} = client, key) when is_binary(key) do
    case Request.rest(client, :delete, "/auth/keys/" <> key) do
      {:ok, _} -> :ok
      {:error, _} = e -> e
    end
  end
end
