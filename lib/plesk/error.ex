defmodule Plesk.Error do
  @moduledoc """
  Error returned by every `Plesk` function as the `{:error, error}` tuple.

  Network/transport failures populate `:reason`; HTTP-level failures populate
  `:status`, `:code` and `:message` (extracted from the Plesk error body when
  possible) and always retain the raw `:body`.
  """

  @type t :: %__MODULE__{
          status: non_neg_integer() | nil,
          code: String.t() | non_neg_integer() | nil,
          message: String.t() | nil,
          body: term(),
          reason: term() | nil
        }

  defexception [:status, :code, :message, :body, :reason]

  @impl true
  def message(%__MODULE__{reason: reason}) when not is_nil(reason),
    do: "Plesk transport error: #{inspect(reason)}"

  def message(%__MODULE__{status: status, message: msg}) when is_binary(msg),
    do: "Plesk API error (HTTP #{status}): #{msg}"

  def message(%__MODULE__{status: status, body: body}),
    do: "Plesk API error (HTTP #{status}): #{inspect(body)}"

  @doc false
  @spec from_response(non_neg_integer(), term()) :: t()
  def from_response(status, body) do
    {code, message} = extract(body)
    %__MODULE__{status: status, code: code, message: message, body: body}
  end

  @doc false
  @spec transport(term()) :: t()
  def transport(reason), do: %__MODULE__{reason: reason}

  defp extract(%{"code" => code, "message" => msg}), do: {code, msg}
  defp extract(%{"errors" => [%{"code" => code, "message" => msg} | _]}), do: {code, msg}
  defp extract(%{"message" => msg}), do: {nil, msg}
  defp extract(_), do: {nil, nil}
end
