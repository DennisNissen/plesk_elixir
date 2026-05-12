defmodule Plesk.RequestTest do
  use Plesk.MockCase

  alias Plesk.{Client, Error, Request}

  test "rest/4 builds URL under /api/v2 and sets API-key header", %{client: client} do
    Plesk.HTTP.Mock.expect(:get, "/api/v2/server", fn req ->
      assert req.url == "http://plesk.test/api/v2/server"
      assert {"x-api-key", "test-key"} in req.headers
      assert {"accept", "application/json"} in req.headers
      {200, %{"hostname" => "h"}}
    end)

    assert {:ok, %{"hostname" => "h"}} = Request.rest(client, :get, "/server")
  end

  test "basic auth header is set when username/password are given" do
    Plesk.HTTP.Mock.expect(:get, "/api/v2/server", fn req ->
      assert {"authorization", "Basic " <> _} = List.keyfind(req.headers, "authorization", 0)
      {200, %{}}
    end)

    client =
      Client.new(
        base_url: "http://plesk.test",
        username: "admin",
        password: "secret",
        adapter: Plesk.HTTP.Mock
      )

    assert {:ok, _} = Request.rest(client, :get, "/server")
  end

  test "non-2xx is mapped to Plesk.Error", %{client: client} do
    Plesk.HTTP.Mock.expect(:get, "/api/v2/clients/1", fn _ ->
      {404, %{"code" => 1014, "message" => "Object not found"}}
    end)

    assert {:error, %Error{status: 404, code: 1014, message: "Object not found"}} =
             Request.rest(client, :get, "/clients/1")
  end

  test "transport errors are mapped to Plesk.Error", %{client: client} do
    Plesk.HTTP.Mock.expect(:get, "/api/v2/server", fn _ -> {:error, :timeout} end)

    assert {:error, %Error{reason: :timeout, status: nil}} =
             Request.rest(client, :get, "/server")
  end

  test "JSON body is serialized with the right content-type", %{client: client} do
    Plesk.HTTP.Mock.expect(:post, "/api/v2/clients", fn req ->
      assert {"content-type", "application/json"} in req.headers
      assert IO.iodata_to_binary(req.body) =~ ~s("name":"Foo")
      {201, %{"id" => 7}}
    end)

    {:ok, _} = Request.rest(client, :post, "/clients", body: %{name: "Foo"})
  end
end
