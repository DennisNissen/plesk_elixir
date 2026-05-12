defmodule Plesk.API.ServerTest do
  use Plesk.MockCase

  alias Plesk.{API, ServerInfo}

  test "info/1 returns a %ServerInfo{}", %{client: client} do
    Plesk.HTTP.Mock.expect(:get, "/api/v2/server", fn _ ->
      {200,
       %{
         "platform" => "Linux",
         "hostname" => "plesk.test",
         "guid" => "abc-123",
         "panel_version" => "18.0.55"
       }}
    end)

    assert {:ok,
            %ServerInfo{
              platform: "Linux",
              hostname: "plesk.test",
              guid: "abc-123",
              panel_version: "18.0.55"
            }} = API.Server.info(client)
  end
end
