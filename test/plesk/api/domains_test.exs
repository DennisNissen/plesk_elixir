defmodule Plesk.API.DomainsTest do
  use Plesk.MockCase

  alias Plesk.{API, Domain}

  test "list/2 decodes a list of domains", %{client: client} do
    Plesk.HTTP.Mock.expect(:get, "/api/v2/domains", fn req ->
      assert req.query in [nil, []]

      {200,
       [
         %{"id" => 1, "name" => "example.com", "hosting_type" => "virtual"},
         %{"id" => 2, "name" => "another.test", "hosting_type" => "none"}
       ]}
    end)

    assert {:ok, [%Domain{name: "example.com"}, %Domain{name: "another.test"}]} =
             API.Domains.list(client)
  end

  test "list/2 forwards ?name= filter (per /api/v2/domains spec)", %{client: client} do
    Plesk.HTTP.Mock.expect(:get, "/api/v2/domains", fn req ->
      assert {"name", "example.com"} in req.query
      {200, [%{"id" => 1, "name" => "example.com"}]}
    end)

    assert {:ok, [%Domain{name: "example.com"}]} =
             API.Domains.list(client, name: "example.com")
  end

  test "get/2", %{client: client} do
    Plesk.HTTP.Mock.expect(:get, "/api/v2/domains/3", fn _ ->
      {200, %{"id" => 3, "name" => "x.example"}}
    end)

    assert {:ok, %Domain{id: 3, name: "x.example"}} = API.Domains.get(client, 3)
  end

  test "create/2 sends the attrs", %{client: client} do
    Plesk.HTTP.Mock.expect(:post, "/api/v2/domains", fn req ->
      body = IO.iodata_to_binary(req.body)
      assert body =~ ~s("name":"new.com")
      assert body =~ ~s("hosting_type":"virtual")
      {201, %{"id" => 9, "name" => "new.com"}}
    end)

    assert {:ok, %Domain{id: 9}} =
             API.Domains.create(client, %{
               name: "new.com",
               hosting_type: "virtual",
               owner_client: %{login: "alice"}
             })
  end

  test "delete/2", %{client: client} do
    Plesk.HTTP.Mock.expect(:delete, "/api/v2/domains/9", fn _ -> {204, ""} end)
    assert :ok = API.Domains.delete(client, 9)
  end

  test "status/2 returns the raw payload", %{client: client} do
    Plesk.HTTP.Mock.expect(:get, "/api/v2/domains/1/status", fn _ ->
      {200, %{"status" => "started"}}
    end)

    assert {:ok, %{"status" => "started"}} = API.Domains.status(client, 1)
  end
end
