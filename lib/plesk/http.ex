defmodule Plesk.HTTP do
  @moduledoc """
  Behaviour for HTTP transports used by `Plesk`.

  The default implementation is `Plesk.HTTP.Req`. A mock implementation,
  `Plesk.HTTP.Mock`, ships for use in tests and library-consumer tests.

  Implementations receive a `%Plesk.Client{}` (so they can read auth/timeouts)
  and the request as a map with these keys:

    * `:method` — `:get | :post | :put | :patch | :delete`
    * `:url` — fully-qualified URL string
    * `:headers` — list of `{name, value}` tuples (already includes auth/JSON)
    * `:query` — keyword/list of query params, may be `nil`
    * `:body` — `iodata` or `nil` (already serialized by the caller)

  They must return one of:

    * `{:ok, %{status: integer, headers: list, body: term}}` — decoded body
      when the adapter knows how (Req does it automatically for JSON);
      otherwise the raw binary.
    * `{:error, term}` — transport failure.
  """

  alias Plesk.Client

  @type request :: %{
          required(:method) => :get | :post | :put | :patch | :delete,
          required(:url) => String.t(),
          required(:headers) => [{String.t(), String.t()}],
          required(:query) => keyword() | nil,
          required(:body) => iodata() | nil
        }

  @type response :: %{status: non_neg_integer(), headers: list(), body: term()}

  @callback request(Client.t(), request()) :: {:ok, response()} | {:error, term()}
end
