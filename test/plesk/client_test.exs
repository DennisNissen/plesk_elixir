defmodule Plesk.ClientTest do
  use ExUnit.Case, async: true

  alias Plesk.Client

  describe "new/1" do
    test "accepts an API key" do
      client = Client.new(base_url: "https://plesk.test:8443", api_key: "k")
      assert client.base_url == "https://plesk.test:8443"
      assert client.auth == {:api_key, "k"}
    end

    test "accepts basic credentials" do
      client = Client.new(base_url: "https://plesk.test", username: "u", password: "p")
      assert client.auth == {:basic, "u", "p"}
    end

    test "accepts XML secret key" do
      client = Client.new(base_url: "https://plesk.test", xml_secret: "s")
      assert client.auth == {:xml_secret, "s"}
    end

    test "trims trailing slash from base_url" do
      assert %Client{base_url: "https://x"} =
               Client.new(base_url: "https://x/", api_key: "k")
    end

    test "requires base_url" do
      assert_raise ArgumentError, ~r/:base_url/, fn ->
        Client.new(api_key: "k")
      end
    end

    test "requires auth" do
      assert_raise ArgumentError, ~r/api_key/, fn ->
        Client.new(base_url: "https://x")
      end
    end

    test "username without password raises" do
      assert_raise ArgumentError, ~r/:password/, fn ->
        Client.new(base_url: "https://x", username: "u")
      end
    end
  end
end
