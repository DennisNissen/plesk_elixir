defmodule Plesk.Decoder do
  @moduledoc """
  Helpers for mapping Plesk JSON payloads into the library's structs.

  Decoding is opinionated and defensive:

    * Only known struct fields are pulled out of the payload — unknown keys are
      preserved in `:raw` instead of being dropped.
    * String keys from the API map to the matching atom struct field. We use
      `String.to_existing_atom/1` so a stray key cannot create a new atom.
    * `nil` and missing keys leave the corresponding struct field at its
      default (`nil`).
  """

  @doc """
  Decode a single map into a struct of `module`.
  """
  @spec cast(map() | nil, module()) :: struct() | nil
  def cast(nil, _module), do: nil

  def cast(map, module) when is_map(map) and is_atom(module) do
    base = struct(module)

    fields =
      base
      |> Map.from_struct()
      |> Map.keys()
      |> List.delete(:raw)

    casted =
      Enum.reduce(fields, base, fn field, acc ->
        case fetch_key(map, field) do
          {:ok, value} -> Map.put(acc, field, value)
          :error -> acc
        end
      end)

    if Map.has_key?(base, :raw), do: Map.put(casted, :raw, map), else: casted
  end

  @doc "Decode a list of maps."
  @spec cast_list(list() | nil, module()) :: [struct()]
  def cast_list(nil, _module), do: []
  def cast_list(list, module) when is_list(list), do: Enum.map(list, &cast(&1, module))

  defp fetch_key(map, field) do
    string_key = Atom.to_string(field)

    cond do
      Map.has_key?(map, field) -> {:ok, Map.get(map, field)}
      Map.has_key?(map, string_key) -> {:ok, Map.get(map, string_key)}
      true -> :error
    end
  end
end
