defmodule Plesk.API.DBUsersTest do
  use Plesk.MockCase

  alias Plesk.{API, DBUser}

  test "list/2 maps :database_id to the ?dbId= query (per spec)", %{client: client} do
    Plesk.HTTP.Mock.expect(:get, "/api/v2/dbusers", fn req ->
      assert {"dbId", 7} in req.query
      {200, [%{"id" => 1, "login" => "u1", "database_id" => 7}]}
    end)

    assert {:ok, [%DBUser{login: "u1", database_id: 7}]} =
             API.DBUsers.list(client, database_id: 7)
  end

  test "create + delete cycle", %{client: client} do
    Plesk.HTTP.Mock.expect(:post, "/api/v2/dbusers", fn _ ->
      {201, %{"id" => 2, "login" => "new"}}
    end)

    Plesk.HTTP.Mock.expect(:delete, "/api/v2/dbusers/2", fn _ -> {204, ""} end)

    {:ok, %DBUser{id: 2}} =
      API.DBUsers.create(client, %{login: "new", password: "p", database_id: 7})

    assert :ok = API.DBUsers.delete(client, 2)
  end
end
