defmodule Plesk.API.Extensions do
  @moduledoc """
  Plesk extension management (CLI-backed: `extension` utility).
  """

  alias Plesk.{API.CLI, Client, CLIResult, Error}

  @doc "List installed extensions."
  @spec list(Client.t()) :: {:ok, CLIResult.t()} | {:error, Error.t()}
  def list(%Client{} = client), do: CLI.call(client, "extension", ["--list"])

  @doc "Install an extension by id."
  @spec install(Client.t(), String.t()) :: {:ok, CLIResult.t()} | {:error, Error.t()}
  def install(%Client{} = client, id) when is_binary(id),
    do: CLI.call(client, "extension", ["--install", id])

  @doc "Uninstall an extension by id."
  @spec uninstall(Client.t(), String.t()) :: {:ok, CLIResult.t()} | {:error, Error.t()}
  def uninstall(%Client{} = client, id) when is_binary(id),
    do: CLI.call(client, "extension", ["--uninstall", id])
end
