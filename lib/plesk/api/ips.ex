defmodule Plesk.API.IPs do
  @moduledoc "Server IP address pool (`/api/v2/ip`)."

  alias Plesk.{Client, Decoder, Error, IPAddress, Request}

  @doc "List all IPs on the server."
  @spec list(Client.t()) :: {:ok, [IPAddress.t()]} | {:error, Error.t()}
  def list(%Client{} = client) do
    with {:ok, payload} <- Request.rest(client, :get, "/ip") do
      {:ok, Decoder.cast_list(payload, IPAddress)}
    end
  end
end
