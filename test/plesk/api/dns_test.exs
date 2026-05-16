defmodule Plesk.API.DNSTest do
  use Plesk.MockCase

  alias Plesk.{API, DNSRecord}

  test "list/2 filters by domain name", %{client: client} do
    Plesk.HTTP.Mock.expect(:get, "/api/v2/dns/records", fn req ->
      assert {"domain", "example.com"} in req.query
      {200, [%{"id" => 1, "domain_id" => 5, "type" => "A", "host" => "@", "value" => "1.2.3.4"}]}
    end)

    assert {:ok, [%DNSRecord{type: "A", host: "@", value: "1.2.3.4"}]} =
             API.DNS.list(client, "example.com")
  end

  test "create/2 posts record attrs", %{client: client} do
    Plesk.HTTP.Mock.expect(:post, "/api/v2/dns/records", fn _ ->
      {201, %{"id" => 99, "type" => "MX", "host" => "mail", "value" => "10 mail.example"}}
    end)

    assert {:ok, %DNSRecord{id: 99, type: "MX"}} =
             API.DNS.create(client, %{type: "MX", host: "mail", value: "10 mail.example"})
  end

  test "delete/2 returns :ok", %{client: client} do
    Plesk.HTTP.Mock.expect(:delete, "/api/v2/dns/records/99", fn _ -> {204, ""} end)
    assert :ok = API.DNS.delete(client, 99)
  end
end
