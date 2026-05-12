defmodule Plesk.Test.MockServer do
  @moduledoc """
  Convenience helper for tests in libraries / apps that depend on `:plesk`.

  Wraps `Plesk.HTTP.Mock` so consumers can register expectations without
  manually wiring up the adapter.

      setup do
        Plesk.Test.MockServer.start()
        :ok
      end

      test "..." do
        client = Plesk.Test.MockServer.client()

        Plesk.Test.MockServer.expect(:get, "/api/v2/server", fn _req ->
          {200, %{"hostname" => "plesk.test"}}
        end)

        assert {:ok, %Plesk.ServerInfo{hostname: "plesk.test"}} = Plesk.server_info(client)
      end
  """

  alias Plesk.HTTP.Mock

  @doc "Start the in-process expectation store. Safe to call repeatedly."
  @spec start() :: :ok
  def start do
    {:ok, _} = Mock.start_link()
    Mock.reset()
    :ok
  end

  @doc "Register an expectation. See `Plesk.HTTP.Mock.expect/3`."
  defdelegate expect(method, path, handler), to: Mock

  @doc "Clear all registered expectations."
  defdelegate reset(), to: Mock

  @doc """
  Build a `Plesk.Client` pre-wired to the mock adapter.

  Accepts the same options as `Plesk.Client.new/1`. `:adapter` is forced to
  `Plesk.HTTP.Mock`; `:base_url` defaults to `"http://plesk.test"`; auth
  defaults to a fixed API key so callers don't have to pass anything.
  """
  @spec client(keyword()) :: Plesk.Client.t()
  def client(opts \\ []) do
    opts
    |> Keyword.put(:adapter, Mock)
    |> Keyword.put_new(:base_url, "http://plesk.test")
    |> Keyword.put_new(:api_key, "test-key")
    |> Plesk.Client.new()
  end
end
