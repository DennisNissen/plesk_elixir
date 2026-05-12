defmodule Plesk.API.IPsTest do
  use Plesk.MockCase

  alias Plesk.{API, IPAddress}

  test "list/1 returns ip addresses", %{client: client} do
    Plesk.HTTP.Mock.expect(:get, "/api/v2/ip", fn _ ->
      {200,
       [
         %{"ip_address" => "203.0.113.10", "netmask" => "255.255.255.0", "type" => "shared"},
         %{"ip_address" => "203.0.113.11", "netmask" => "255.255.255.0", "type" => "dedicated"}
       ]}
    end)

    assert {:ok, [%IPAddress{ip_address: "203.0.113.10"}, %IPAddress{type: "dedicated"}]} =
             API.IPs.list(client)
  end
end
