defmodule Plesk.Client do
  @moduledoc """
  Configuration struct passed to every API call.

  Build one with `new/1` and reuse it. The struct is immutable and safe to
  share across processes.

  ## Examples

      # API-key authentication (recommended)
      iex> Plesk.Client.new(base_url: "https://plesk.example.com:8443", api_key: "abc")
      ...> |> Map.take([:base_url, :auth])
      %{base_url: "https://plesk.example.com:8443", auth: {:api_key, "abc"}}

      # Basic authentication
      iex> Plesk.Client.new(base_url: "https://plesk.example.com:8443",
      ...>                  username: "admin", password: "s3cret") |> Map.fetch!(:auth)
      {:basic, "admin", "s3cret"}
  """

  alias Plesk.HTTP

  @enforce_keys [:base_url, :auth]
  defstruct [
    :base_url,
    :auth,
    adapter: HTTP.Req,
    adapter_opts: [],
    receive_timeout: 30_000,
    ssl: []
  ]

  @type auth ::
          {:basic, String.t(), String.t()}
          | {:api_key, String.t()}
          | {:xml_secret, String.t()}

  @type t :: %__MODULE__{
          base_url: String.t(),
          auth: auth(),
          adapter: module(),
          adapter_opts: keyword(),
          receive_timeout: pos_integer(),
          ssl: keyword()
        }

  @doc """
  Build a client.

  ## Options

    * `:base_url` — required. e.g. `https://plesk.example.com:8443`.
    * `:api_key` — string. Mutually exclusive with `:username`/`:password`.
    * `:username` / `:password` — basic auth credentials.
    * `:xml_secret` — secret key for the legacy XML-API (`KEY` header).
    * `:adapter` — module implementing `Plesk.HTTP` (default `Plesk.HTTP.Req`).
    * `:adapter_opts` — keyword passed to the adapter unchanged.
    * `:receive_timeout` — milliseconds; default `30_000`.
    * `:ssl` — keyword forwarded as `connect_options: [transport_opts: ...]`.

  Raises `ArgumentError` if no usable auth is supplied or `:base_url` is missing.
  """
  @spec new(keyword()) :: t()
  def new(opts) when is_list(opts) do
    base_url =
      Keyword.get(opts, :base_url) ||
        raise ArgumentError, "Plesk.Client.new/1 requires :base_url"

    %__MODULE__{
      base_url: trim_trailing_slash(base_url),
      auth: resolve_auth(opts),
      adapter: Keyword.get(opts, :adapter, HTTP.Req),
      adapter_opts: Keyword.get(opts, :adapter_opts, []),
      receive_timeout: Keyword.get(opts, :receive_timeout, 30_000),
      ssl: Keyword.get(opts, :ssl, [])
    }
  end

  defp resolve_auth(opts) do
    cond do
      key = Keyword.get(opts, :api_key) ->
        {:api_key, key}

      user = Keyword.get(opts, :username) ->
        pass =
          Keyword.get(opts, :password) ||
            raise ArgumentError, ":password is required when :username is given"

        {:basic, user, pass}

      key = Keyword.get(opts, :xml_secret) ->
        {:xml_secret, key}

      true ->
        raise ArgumentError,
              "Plesk.Client.new/1 requires one of :api_key, :username/:password, or :xml_secret"
    end
  end

  defp trim_trailing_slash(url), do: String.replace_trailing(url, "/", "")
end
