defmodule Plesk.API.ClientsTest do
  use Plesk.MockCase

  alias Plesk.{API, Customer}

  test "list/2 returns customers, no query when no opts", %{client: client} do
    Plesk.HTTP.Mock.expect(:get, "/api/v2/clients", fn req ->
      assert req.query in [nil, []]
      {200, [%{"id" => 1, "name" => "Alice"}, %{"id" => 2, "name" => "Bob"}]}
    end)

    assert {:ok, [%Customer{id: 1, name: "Alice"}, %Customer{id: 2, name: "Bob"}]} =
             API.Clients.list(client)
  end

  test "list/2 forwards filters and pagination", %{client: client} do
    Plesk.HTTP.Mock.expect(:get, "/api/v2/clients", fn req ->
      assert {"filter[login]", "alice"} in req.query
      assert {"limit", 10} in req.query
      assert {"offset", 20} in req.query
      {200, []}
    end)

    assert {:ok, []} = API.Clients.list(client, filter: [login: "alice"], limit: 10, offset: 20)
  end

  test "get/2 fetches one", %{client: client} do
    Plesk.HTTP.Mock.expect(:get, "/api/v2/clients/7", fn _ ->
      {200, %{"id" => 7, "name" => "Carol", "login" => "carol"}}
    end)

    assert {:ok, %Customer{id: 7, login: "carol"}} = API.Clients.get(client, 7)
  end

  test "create/2 posts the attrs", %{client: client} do
    Plesk.HTTP.Mock.expect(:post, "/api/v2/clients", fn req ->
      assert IO.iodata_to_binary(req.body) =~ ~s("name":"New")
      {201, %{"id" => 99, "name" => "New"}}
    end)

    assert {:ok, %Customer{id: 99, name: "New"}} =
             API.Clients.create(client, %{name: "New", login: "new", password: "p"})
  end

  test "update/3 puts the attrs", %{client: client} do
    Plesk.HTTP.Mock.expect(:put, "/api/v2/clients/1", fn _ ->
      {200, %{"id" => 1, "name" => "Renamed"}}
    end)

    assert {:ok, %Customer{name: "Renamed"}} =
             API.Clients.update(client, 1, %{name: "Renamed"})
  end

  test "delete/2 returns :ok", %{client: client} do
    Plesk.HTTP.Mock.expect(:delete, "/api/v2/clients/1", fn _ -> {204, ""} end)
    assert :ok = API.Clients.delete(client, 1)
  end

  test "non-2xx is bubbled as a Plesk.Error", %{client: client} do
    Plesk.HTTP.Mock.expect(:get, "/api/v2/clients/404", fn _ ->
      {404, %{"code" => 1014, "message" => "Object not found"}}
    end)

    assert {:error, %Plesk.Error{status: 404, message: "Object not found"}} =
             API.Clients.get(client, 404)
  end
end
