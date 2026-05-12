defmodule Plesk.API.Mail do
  @moduledoc """
  Mail account management.

  Routed through `Plesk.API.CLI` (`mail` utility) because the REST surface for
  mail in Plesk Obsidian is currently limited.
  """

  alias Plesk.{API.CLI, Client, CLIResult, Error}

  @doc "Create a mailbox."
  @spec create_mailbox(Client.t(), String.t(), String.t(), keyword()) ::
          {:ok, CLIResult.t()} | {:error, Error.t()}
  def create_mailbox(%Client{} = client, address, password, opts \\ []) do
    extra = Keyword.get(opts, :extra, [])

    CLI.call(
      client,
      "mail",
      ["--create", address, "-passwd", password, "-mailbox", "true"] ++ extra
    )
  end

  @doc "Delete a mailbox."
  @spec delete_mailbox(Client.t(), String.t()) :: {:ok, CLIResult.t()} | {:error, Error.t()}
  def delete_mailbox(%Client{} = client, address) when is_binary(address) do
    CLI.call(client, "mail", ["--remove", address])
  end

  @doc "List mail accounts on a domain."
  @spec list(Client.t(), String.t()) :: {:ok, CLIResult.t()} | {:error, Error.t()}
  def list(%Client{} = client, domain) when is_binary(domain) do
    CLI.call(client, "mail", ["--list", domain])
  end

  @doc "Show details about a single mail account."
  @spec info(Client.t(), String.t()) :: {:ok, CLIResult.t()} | {:error, Error.t()}
  def info(%Client{} = client, address) when is_binary(address) do
    CLI.call(client, "mail", ["--info", address])
  end
end
