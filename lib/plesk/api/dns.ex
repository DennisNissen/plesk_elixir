defmodule Plesk.API.DNS do
  @moduledoc "DNS record management for a domain (`/api/v2/dns/records`)."

  alias Plesk.{Client, Decoder, DNSRecord, Error, Request}

  @doc "List DNS records for the given domain."
  @spec list(Client.t(), non_neg_integer()) :: {:ok, [DNSRecord.t()]} | {:error, Error.t()}
  def list(%Client{} = client, domain_id) when is_integer(domain_id) do
    with {:ok, payload} <-
           Request.rest(client, :get, "/dns/records",
             query: [{"domain_id", domain_id}]
           ) do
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
    case Request.rest(client, :delete, "/dns/records/#{id}") do
      {:ok, _} -> :ok
      {:error, _} = e -> e
    end
  end
end
