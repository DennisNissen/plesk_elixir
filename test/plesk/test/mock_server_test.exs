defmodule Plesk.Test.MockServerTest do
  use ExUnit.Case, async: false

  alias Plesk.Test.MockServer

  setup do
    MockServer.start()
    :ok
  end

  test "client/1 returns a Plesk.Client wired to the mock adapter" do
    client = MockServer.client()
    assert client.adapter == Plesk.HTTP.Mock
    assert client.base_url == "http://plesk.test"
    assert client.auth == {:api_key, "test-key"}
  end

  test "expect/3 + a real Plesk call goes through the mock end to end" do
    client = MockServer.client()

    MockServer.expect(:get, "/api/v2/server", fn _ ->
      {200, %{"hostname" => "fake-host", "panel_version" => "18.0.55"}}
    end)

    assert {:ok, %Plesk.ServerInfo{hostname: "fake-host", panel_version: "18.0.55"}} =
             Plesk.server_info(client)
  end
end
