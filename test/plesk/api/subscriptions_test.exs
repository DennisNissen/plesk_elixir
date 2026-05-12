defmodule Plesk.API.SubscriptionsTest do
  use Plesk.MockCase

  alias Plesk.{API, Subscription}

  test "list/1 maps domains to subscriptions", %{client: client} do
    Plesk.HTTP.Mock.expect(:get, "/api/v2/domains", fn _ ->
      {200,
       [
         %{
           "id" => 1,
           "name" => "example.com",
           "owner_login" => "alice",
           "ipv4" => ["1.2.3.4"],
           "plan" => %{"name" => "Basic"},
           "status" => 0
         }
       ]}
    end)

    assert {:ok,
            [
              %Subscription{
                id: 1,
                name: "example.com",
                owner_login: "alice",
                plan_name: "Basic",
                ip_addresses: ["1.2.3.4"]
              }
            ]} = API.Subscriptions.list(client)
  end

  test "suspend/activate delegate to CLI", %{client: client} do
    Plesk.HTTP.Mock.expect(:post, "/api/v2/cli/subscription/call", fn req ->
      assert IO.iodata_to_binary(req.body) =~ "--off"
      {200, %{"code" => 0, "stdout" => "ok", "stderr" => ""}}
    end)

    {:ok, %Plesk.CLIResult{}} = API.Subscriptions.suspend(client, "example.com")

    Plesk.HTTP.Mock.expect(:post, "/api/v2/cli/subscription/call", fn req ->
      assert IO.iodata_to_binary(req.body) =~ "--on"
      {200, %{"code" => 0, "stdout" => "ok", "stderr" => ""}}
    end)

    {:ok, %Plesk.CLIResult{}} = API.Subscriptions.activate(client, "example.com")
  end
end
