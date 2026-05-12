defmodule Plesk.API.ServicePlansTest do
  use Plesk.MockCase

  alias Plesk.{API, ServicePlan}

  test "list/1 parses CLI stdout into ServicePlan structs", %{client: client} do
    Plesk.HTTP.Mock.expect(:post, "/api/v2/cli/service_plan/call", fn _ ->
      {200, %{"code" => 0, "stdout" => "Basic\nPro\nEnterprise\n", "stderr" => ""}}
    end)

    assert {:ok,
            [
              %ServicePlan{name: "Basic"},
              %ServicePlan{name: "Pro"},
              %ServicePlan{name: "Enterprise"}
            ]} = API.ServicePlans.list(client)
  end

  test "info/2 returns the raw CLIResult", %{client: client} do
    Plesk.HTTP.Mock.expect(:post, "/api/v2/cli/service_plan/call", fn req ->
      body = IO.iodata_to_binary(req.body)
      assert body =~ "--info"
      assert body =~ "Basic"
      {200, %{"code" => 0, "stdout" => "details", "stderr" => ""}}
    end)

    assert {:ok, %Plesk.CLIResult{stdout: "details"}} = API.ServicePlans.info(client, "Basic")
  end
end
