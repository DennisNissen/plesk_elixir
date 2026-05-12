defmodule Plesk do
  @moduledoc """
  Elixir client for the [Plesk Obsidian](https://docs.plesk.com/en-US/obsidian/)
  admin API.

  This module is a thin façade that delegates to the resource modules under
  `Plesk.API.*`. Build a `Plesk.Client` once and pass it to every call.

  ## Quick start

      client = Plesk.Client.new(
        base_url: "https://plesk.example.com:8443",
        api_key: System.fetch_env!("PLESK_API_KEY")
      )

      {:ok, info}    = Plesk.server_info(client)
      {:ok, domains} = Plesk.list_domains(client)

  ## Authentication

  Either API-key (recommended) or basic auth:

      Plesk.Client.new(base_url: url, api_key: key)
      Plesk.Client.new(base_url: url, username: "admin", password: "...")

  ## Testing

  Use `Plesk.HTTP.Mock` as the adapter, or the `Plesk.Test.MockServer` helper
  in downstream apps:

      client = Plesk.Test.MockServer.client()
      Plesk.Test.MockServer.expect(:get, "/api/v2/domains", fn _conn ->
        {200, %{"domains" => [%{"id" => 1, "name" => "example.com"}]}}
      end)

      {:ok, [%Plesk.Domain{name: "example.com"}]} = Plesk.list_domains(client)
  """

  alias Plesk.{API, Client}

  # ---------- Server ----------

  @doc "See `Plesk.API.Server.info/1`."
  @spec server_info(Client.t()) :: {:ok, Plesk.ServerInfo.t()} | {:error, Plesk.Error.t()}
  defdelegate server_info(client), to: API.Server, as: :info

  # ---------- Auth ----------

  defdelegate create_api_key(client, body \\ %{}), to: API.Auth, as: :create_key
  defdelegate delete_api_key(client, key), to: API.Auth, as: :delete_key

  # ---------- Customers ----------
  # The `Customer` struct is named to avoid clashing with `Plesk.Client`
  # (the configuration struct). The Plesk REST API still calls them "clients"
  # under the hood.

  defdelegate list_customers(client, opts \\ []), to: API.Clients, as: :list
  defdelegate get_customer(client, id), to: API.Clients, as: :get
  defdelegate create_customer(client, attrs), to: API.Clients, as: :create
  defdelegate update_customer(client, id, attrs), to: API.Clients, as: :update
  defdelegate delete_customer(client, id), to: API.Clients, as: :delete

  # ---------- Domains ----------

  defdelegate list_domains(client, opts \\ []), to: API.Domains, as: :list
  defdelegate get_domain(client, id), to: API.Domains, as: :get
  defdelegate create_domain(client, attrs), to: API.Domains, as: :create
  defdelegate update_domain(client, id, attrs), to: API.Domains, as: :update
  defdelegate delete_domain(client, id), to: API.Domains, as: :delete

  # ---------- DNS ----------

  defdelegate list_dns_records(client, domain_id), to: API.DNS, as: :list
  defdelegate create_dns_record(client, attrs), to: API.DNS, as: :create
  defdelegate delete_dns_record(client, id), to: API.DNS, as: :delete

  # ---------- IPs ----------

  defdelegate list_ips(client), to: API.IPs, as: :list

  # ---------- Databases ----------

  defdelegate list_databases(client, opts \\ []), to: API.Databases, as: :list
  defdelegate get_database(client, id), to: API.Databases, as: :get
  defdelegate create_database(client, attrs), to: API.Databases, as: :create
  defdelegate delete_database(client, id), to: API.Databases, as: :delete

  # ---------- DB users ----------

  defdelegate list_db_users(client, opts \\ []), to: API.DBUsers, as: :list
  defdelegate get_db_user(client, id), to: API.DBUsers, as: :get
  defdelegate create_db_user(client, attrs), to: API.DBUsers, as: :create
  defdelegate update_db_user(client, id, attrs), to: API.DBUsers, as: :update
  defdelegate delete_db_user(client, id), to: API.DBUsers, as: :delete

  # ---------- FTP users ----------

  defdelegate list_ftp_users(client, opts \\ []), to: API.FTPUsers, as: :list
  defdelegate get_ftp_user(client, name), to: API.FTPUsers, as: :get
  defdelegate create_ftp_user(client, attrs), to: API.FTPUsers, as: :create
  defdelegate update_ftp_user(client, name, attrs), to: API.FTPUsers, as: :update
  defdelegate delete_ftp_user(client, name), to: API.FTPUsers, as: :delete

  # ---------- CLI / power user ----------

  defdelegate cli(client, utility, params \\ []), to: API.CLI, as: :call
end
