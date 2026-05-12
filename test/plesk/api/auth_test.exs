defmodule Plesk.API.AuthTest do
  use Plesk.MockCase

  alias Plesk.{API, APIKey}

  test "create_key/2 posts to /auth/keys and decodes the response", %{client: client} do
    Plesk.HTTP.Mock.expect(:post, "/api/v2/auth/keys", fn req ->
      assert IO.iodata_to_binary(req.body) =~ ~s("description":"test")

      {201,
       %{
         "key" => "k-1",
         "login" => "admin",
         "ip_address" => "1.2.3.4",
         "description" => "test"
       }}
    end)

    assert {:ok, %APIKey{key: "k-1", login: "admin"}} =
             API.Auth.create_key(client, %{description: "test"})
  end

  test "delete_key/2 returns :ok on success", %{client: client} do
    Plesk.HTTP.Mock.expect(:delete, "/api/v2/auth/keys/k-1", fn _ -> {204, ""} end)
    assert :ok = API.Auth.delete_key(client, "k-1")
  end
end
