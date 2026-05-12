defmodule Plesk.API.Server do
  @moduledoc "Server-wide endpoints (`/api/v2/server`)."

  alias Plesk.{Client, Decoder, Error, Request, ServerInfo}

  @doc "Return server metadata: hostname, panel version, GUID, etc."
  @spec info(Client.t()) :: {:ok, ServerInfo.t()} | {:error, Error.t()}
  def info(%Client{} = client) do
    with {:ok, payload} <- Request.rest(client, :get, "/server") do
      {:ok, Decoder.cast(payload, ServerInfo)}
    end
  end
end
