defmodule Plesk.HTTP.MockTest do
  use ExUnit.Case, async: false

  alias Plesk.HTTP.Mock

  setup do
    {:ok, _} = Mock.start_link()
    Mock.reset()
    :ok
  end

  test "matches by method+path and returns the body verbatim" do
    Mock.expect(:get, "/foo", fn _ -> {200, %{"a" => 1}} end)

    client = Plesk.Test.MockServer.client(base_url: "http://x")

    assert {:ok, %{status: 200, body: %{"a" => 1}}} =
             Mock.request(client, %{
               method: :get,
               url: "http://x/foo",
               headers: [],
               query: nil,
               body: nil
             })
  end

  test "returns an error when no expectation is registered" do
    client = Plesk.Test.MockServer.client(base_url: "http://x")

    assert {:error, msg} =
             Mock.request(client, %{
               method: :get,
               url: "http://x/missing",
               headers: [],
               query: nil,
               body: nil
             })

    assert msg =~ "no expectation"
  end

  test "expectations are FIFO" do
    Mock.expect(:get, "/x", fn _ -> {200, %{"n" => 1}} end)
    Mock.expect(:get, "/x", fn _ -> {200, %{"n" => 2}} end)

    client = Plesk.Test.MockServer.client(base_url: "http://x")

    assert {:ok, %{body: %{"n" => 1}}} =
             Mock.request(client, %{
               method: :get,
               url: "http://x/x",
               headers: [],
               query: nil,
               body: nil
             })

    assert {:ok, %{body: %{"n" => 2}}} =
             Mock.request(client, %{
               method: :get,
               url: "http://x/x",
               headers: [],
               query: nil,
               body: nil
             })
  end

  test "handler can simulate transport error" do
    Mock.expect(:post, "/p", fn _ -> {:error, :nxdomain} end)
    client = Plesk.Test.MockServer.client(base_url: "http://x")

    assert {:error, :nxdomain} =
             Mock.request(client, %{
               method: :post,
               url: "http://x/p",
               headers: [],
               query: nil,
               body: nil
             })
  end
end
