defmodule Plesk.DecoderTest do
  use ExUnit.Case, async: true

  alias Plesk.{Decoder, Domain}

  test "casts a map with string keys to a struct" do
    map = %{"id" => 1, "name" => "example.com", "hosting_type" => "virtual"}
    domain = Decoder.cast(map, Domain)

    assert %Domain{id: 1, name: "example.com", hosting_type: "virtual"} = domain
    assert domain.raw == map
  end

  test "ignores unknown keys but preserves them in :raw" do
    map = %{"name" => "x", "wat" => "wat"}
    domain = Decoder.cast(map, Domain)
    assert domain.name == "x"
    assert domain.raw == map
  end

  test "cast/2 returns nil for nil input" do
    assert Decoder.cast(nil, Domain) == nil
  end

  test "cast_list/2 maps a list" do
    list = [%{"name" => "a"}, %{"name" => "b"}]
    assert [%Domain{name: "a"}, %Domain{name: "b"}] = Decoder.cast_list(list, Domain)
  end

  test "cast_list/2 returns [] for nil" do
    assert Decoder.cast_list(nil, Domain) == []
  end
end
