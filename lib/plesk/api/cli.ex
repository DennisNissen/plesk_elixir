defmodule Plesk.API.CLI do
  @moduledoc """
  Generic CLI utility invocation (`POST /api/v2/cli/<utility>/call`).

  Used by Plesk to expose CLI utilities that are not directly mapped onto
  REST resources (service plans, subscriptions, mail, extensions, etc.).
  Resource modules in this library wrap the relevant invocations, but the
  raw entrypoint is also exposed for power users.

  ## Example

      iex> Plesk.API.CLI.call(client, "service_plan", ["--list"])
      {:ok, %Plesk.CLIResult{code: 0, stdout: "Basic\\nPro", stderr: nil}}
  """

  alias Plesk.{Client, CLIResult, Decoder, Error, Request}

  @typedoc "A single CLI token. Plesk expects each argument as a separate string."
  @type param :: String.t()

  @doc """
  Run `<utility> <params...>`. `params` is a flat list of CLI tokens.

      Plesk.API.CLI.call(client, "domain", ["--create", "example.com",
                                            "-owner", "customer"])
  """
  @spec call(Client.t(), String.t(), [param()]) :: {:ok, CLIResult.t()} | {:error, Error.t()}
  def call(%Client{} = client, utility, params \\ [])
      when is_binary(utility) and is_list(params) do
    body = %{params: params}

    with {:ok, payload} <- Request.rest(client, :post, "/cli/#{utility}/call", body: body) do
      {:ok, Decoder.cast(payload, CLIResult)}
    end
  end
end
