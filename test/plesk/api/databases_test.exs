defmodule Plesk.API.DatabasesTest do
  use Plesk.MockCase

  alias Plesk.{API, Database}

  test "list/2 with domain filter (by name, per /api/v2/databases spec)", %{client: client} do
    Plesk.HTTP.Mock.expect(:get, "/api/v2/databases", fn req ->
      assert {"domain", "example.com"} in req.query
      {200, [%{"id" => 1, "name" => "blog", "type" => "mysql"}]}
    end)

    assert {:ok, [%Database{name: "blog", type: "mysql"}]} =
             API.Databases.list(client, domain: "example.com")
  end

  test "list/2 without filter sends no query", %{client: client} do
    Plesk.HTTP.Mock.expect(:get, "/api/v2/databases", fn req ->
      assert req.query in [nil, []]
      {200, []}
    end)

    assert {:ok, []} = API.Databases.list(client)
  end

  test "get/2", %{client: client} do
    Plesk.HTTP.Mock.expect(:get, "/api/v2/databases/1", fn _ ->
      {200, %{"id" => 1, "name" => "blog"}}
    end)

    assert {:ok, %Database{id: 1, name: "blog"}} = API.Databases.get(client, 1)
  end

  test "create/2", %{client: client} do
    Plesk.HTTP.Mock.expect(:post, "/api/v2/databases", fn _ ->
      {201, %{"id" => 99, "name" => "shop", "type" => "mysql"}}
    end)

    assert {:ok, %Database{id: 99}} =
             API.Databases.create(client, %{
               name: "shop",
               type: "mysql",
               parent_domain: "example.com"
             })
  end

  test "delete/2", %{client: client} do
    Plesk.HTTP.Mock.expect(:delete, "/api/v2/databases/99", fn _ -> {204, ""} end)
    assert :ok = API.Databases.delete(client, 99)
  end
end
