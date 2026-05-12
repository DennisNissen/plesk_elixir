defmodule Plesk.ErrorTest do
  use ExUnit.Case, async: true

  alias Plesk.Error

  test "extracts code and message from a Plesk error envelope" do
    body = %{"code" => 1014, "message" => "Object not found"}
    err = Error.from_response(404, body)

    assert err.status == 404
    assert err.code == 1014
    assert err.message == "Object not found"
    assert err.body == body
  end

  test "extracts the first error from an errors array" do
    body = %{"errors" => [%{"code" => 422, "message" => "boom"}]}
    assert %Error{code: 422, message: "boom"} = Error.from_response(422, body)
  end

  test "falls back to status-only message" do
    err = Error.from_response(500, "internal")
    assert err.status == 500
    assert err.message == nil
    assert err.body == "internal"
  end

  test "transport/1 sets :reason" do
    err = Error.transport(:timeout)
    assert err.reason == :timeout
    assert err.status == nil
  end

  test "Exception.message/1" do
    assert Exception.message(Error.from_response(403, %{"message" => "nope"})) =~ "403"
    assert Exception.message(Error.transport(:econnrefused)) =~ "econnrefused"
  end
end
