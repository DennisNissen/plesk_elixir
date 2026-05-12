defmodule Plesk.API.Subscriptions do
  @moduledoc """
  Subscription management.

  REST coverage of subscriptions in Plesk Obsidian is partial, so most
  operations route through `Plesk.API.CLI` (`subscription` utility). The
  `/domains` endpoint also returns webspaces and can be used to fetch the
  high-level subscription info.
  """

  alias Plesk.{API.CLI, API.Domains, Client, Domain, Error, Subscription}

  @doc "List subscriptions (returns the webspaces from `/api/v2/domains`)."
  @spec list(Client.t()) :: {:ok, [Subscription.t()]} | {:error, Error.t()}
  def list(%Client{} = client) do
    with {:ok, domains} <- Domains.list(client) do
      {:ok, Enum.map(domains, &to_subscription/1)}
    end
  end

  @doc "Suspend a subscription by name."
  @spec suspend(Client.t(), String.t()) :: {:ok, Plesk.CLIResult.t()} | {:error, Error.t()}
  def suspend(%Client{} = client, name) when is_binary(name) do
    CLI.call(client, "subscription", ["--off", name])
  end

  @doc "Activate (un-suspend) a subscription by name."
  @spec activate(Client.t(), String.t()) :: {:ok, Plesk.CLIResult.t()} | {:error, Error.t()}
  def activate(%Client{} = client, name) when is_binary(name) do
    CLI.call(client, "subscription", ["--on", name])
  end

  defp to_subscription(%Domain{} = d) do
    %Subscription{
      id: d.id,
      name: d.name,
      owner_login: d.owner_login,
      plan_name: d.plan && d.plan["name"],
      status: d.status,
      ip_addresses: d.ipv4,
      domains: [d.name],
      raw: d.raw
    }
  end
end
