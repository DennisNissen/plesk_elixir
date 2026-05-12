defmodule Plesk.MockCase do
  @moduledoc """
  Test case template that gives each test a fresh mock adapter and a
  pre-built client.

  Tests are `async: false` because the mock store lives in a single named
  agent, but expectations are keyed by caller pid so different test pids
  remain isolated across the same agent.
  """

  use ExUnit.CaseTemplate

  using do
    quote do
      alias Plesk.HTTP.Mock
    end
  end

  setup do
    {:ok, _} = Plesk.HTTP.Mock.start_link()
    Plesk.HTTP.Mock.reset()
    client = Plesk.Test.MockServer.client()
    {:ok, client: client}
  end
end
