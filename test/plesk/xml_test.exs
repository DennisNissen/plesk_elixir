defmodule Plesk.XMLTest do
  use ExUnit.Case, async: false

  alias Plesk.{Client, HTTP.Mock, XML}

  setup do
    {:ok, _} = Mock.start_link()
    Mock.reset()
    :ok
  end

  test "request/2 posts to the legacy agent.php endpoint with basic auth" do
    Mock.expect(:post, "/enterprise/control/agent.php", fn req ->
      assert {"content-type", "text/xml"} in req.headers
      assert {"http_auth_login", "admin"} in req.headers
      assert {"http_auth_passwd", "secret"} in req.headers
      assert IO.iodata_to_binary(req.body) =~ "<server>"

      {200, [{"content-type", "text/xml"}],
       ~s(<?xml version="1.0"?><packet><server><get><result><status>ok</status></result></get></server></packet>)}
    end)

    client =
      Client.new(
        base_url: "http://plesk.test",
        username: "admin",
        password: "secret",
        adapter: Mock
      )

    packet = ~s(<packet><server><get><stat/></get></server></packet>)

    assert {:ok, %{"packet" => %{"server" => %{"get" => %{"result" => %{"status" => "ok"}}}}}} =
             XML.request(client, packet)
  end

  test "API-key auth raises (not supported by the XML-API)" do
    client = Plesk.Test.MockServer.client()

    assert_raise ArgumentError, ~r/XML-API does not accept :api_key/, fn ->
      XML.request(client, "<packet/>")
    end
  end

  test "uses secret key header when :xml_secret is configured" do
    Mock.expect(:post, "/enterprise/control/agent.php", fn req ->
      assert {"key", "s3cret"} in req.headers
      {200, [{"content-type", "text/xml"}], "<packet><server/></packet>"}
    end)

    client =
      Client.new(
        base_url: "http://plesk.test",
        xml_secret: "s3cret",
        adapter: Mock
      )

    assert {:ok, _} = XML.request(client, "<packet><server/></packet>")
  end
end
