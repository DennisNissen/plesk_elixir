defmodule Plesk.API.DNS do
  @moduledoc "DNS record management for a domain (`/api/v2/dns/records`)."

  alias Plesk.{Client, Decoder, DNSRecord, Error, Request}

  @doc """
  List DNS records for the given domain.

  `domain` is the domain name (e.g. `"example.com"`), matching the required
  `?domain=` query parameter of `/api/v2/dns/records`.
  """
  @spec list(Client.t(), String.t()) :: {:ok, [DNSRecord.t()]} | {:error, Error.t()}
  def list(%Client{} = client, domain) when is_binary(domain) do
    with {:ok, payload} <-
           Request.rest(client, :get, "/dns/records", query: [{"domain", domain}]) do
      {:ok, Decoder.cast_list(payload, DNSRecord)}
    end
  end

  @doc "Create a DNS record."
  @spec create(Client.t(), map()) :: {:ok, DNSRecord.t()} | {:error, Error.t()}
  def create(%Client{} = client, attrs) when is_map(attrs) do
    with {:ok, payload} <- Request.rest(client, :post, "/dns/records", body: attrs) do
      {:ok, Decoder.cast(payload, DNSRecord)}
    end
  end

  @doc "Delete a DNS record by id."
  @spec delete(Client.t(), non_neg_integer()) :: :ok | {:error, Error.t()}
  def delete(%Client{} = client, id) when is_integer(id) do
    Request.delete_ok(client, "/dns/records/#{id}")
  end
end
