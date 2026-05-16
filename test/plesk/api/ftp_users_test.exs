defmodule Plesk.API.FTPUsersTest do
  use Plesk.MockCase

  alias Plesk.{API, FTPUser}

  test "list/2 without filter", %{client: client} do
    Plesk.HTTP.Mock.expect(:get, "/api/v2/ftpusers", fn _ ->
      {200, [%{"name" => "alice", "home" => "/var/www/vhosts/alice"}]}
    end)

    assert {:ok, [%FTPUser{name: "alice"}]} = API.FTPUsers.list(client)
  end

  test "list/2 with domain filter", %{client: client} do
    Plesk.HTTP.Mock.expect(:get, "/api/v2/ftpusers", fn req ->
      assert {"domain", "example.com"} in req.query
      {200, []}
    end)

    assert {:ok, []} = API.FTPUsers.list(client, domain: "example.com")
  end

  test "list/2 with name + domain filter", %{client: client} do
    Plesk.HTTP.Mock.expect(:get, "/api/v2/ftpusers", fn req ->
      assert {"name", "alice"} in req.query
      assert {"domain", "example.com"} in req.query
      {200, []}
    end)

    assert {:ok, []} = API.FTPUsers.list(client, name: "alice", domain: "example.com")
  end

  test "get / update / delete", %{client: client} do
    Plesk.HTTP.Mock.expect(:get, "/api/v2/ftpusers/alice", fn _ ->
      {200, %{"name" => "alice", "home" => "/var/www/vhosts/alice"}}
    end)

    Plesk.HTTP.Mock.expect(:put, "/api/v2/ftpusers/alice", fn _ ->
      {200, %{"name" => "alice", "home" => "/new"}}
    end)

    Plesk.HTTP.Mock.expect(:delete, "/api/v2/ftpusers/alice", fn _ -> {204, ""} end)

    {:ok, %FTPUser{name: "alice"}} = API.FTPUsers.get(client, "alice")
    {:ok, %FTPUser{home: "/new"}} = API.FTPUsers.update(client, "alice", %{home: "/new"})
    assert :ok = API.FTPUsers.delete(client, "alice")
  end
end
