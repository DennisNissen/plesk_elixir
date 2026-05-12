defmodule Plesk.API.CLITest do
  use Plesk.MockCase

  alias Plesk.{API, CLIResult}

  test "call/3 posts to /cli/<utility>/call with params", %{client: client} do
    Plesk.HTTP.Mock.expect(:post, "/api/v2/cli/service_plan/call", fn req ->
      body = IO.iodata_to_binary(req.body)
      assert body =~ ~s("params":["--list"])
      {200, %{"code" => 0, "stdout" => "Basic\nPro\n", "stderr" => ""}}
    end)

    assert {:ok, %CLIResult{code: 0, stdout: "Basic\nPro\n"}} =
             API.CLI.call(client, "service_plan", ["--list"])
  end

  test "non-2xx is mapped to Plesk.Error", %{client: client} do
    Plesk.HTTP.Mock.expect(:post, "/api/v2/cli/unknown/call", fn _ ->
      {422, %{"code" => 1, "message" => "Unknown utility"}}
    end)

    assert {:error, %Plesk.Error{status: 422, message: "Unknown utility"}} =
             API.CLI.call(client, "unknown")
  end
end
