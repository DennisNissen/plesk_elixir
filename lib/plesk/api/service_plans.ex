defmodule Plesk.API.ServicePlans do
  @moduledoc """
  Service-plan management.

  REST coverage of service plans in Plesk Obsidian is still partial, so this
  module is implemented on top of `Plesk.API.CLI` (`service_plan` utility).
  The shape may evolve once a first-class REST endpoint is published.
  """

  alias Plesk.{API.CLI, Client, CLIResult, Error, ServicePlan}

  @doc "List service-plan names available on the server."
  @spec list(Client.t()) :: {:ok, [ServicePlan.t()]} | {:error, Error.t()}
  def list(%Client{} = client) do
    with {:ok, %CLIResult{stdout: stdout}} <- CLI.call(client, "service_plan", ["--list"]) do
      plans =
        stdout
        |> to_string()
        |> String.split(["\n", "\r"], trim: true)
        |> Enum.map(&%ServicePlan{name: String.trim(&1)})

      {:ok, plans}
    end
  end

  @doc "Show details of a single service plan by name."
  @spec info(Client.t(), String.t()) :: {:ok, CLIResult.t()} | {:error, Error.t()}
  def info(%Client{} = client, name) when is_binary(name) do
    CLI.call(client, "service_plan", ["--info", name])
  end
end
