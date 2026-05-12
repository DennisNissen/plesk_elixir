defmodule Plesk.APIKey do
  @moduledoc "Result of `POST /api/v2/auth/keys`."

  @type t :: %__MODULE__{
          key: String.t() | nil,
          login: String.t() | nil,
          ip_address: String.t() | nil,
          description: String.t() | nil,
          raw: map() | nil
        }

  defstruct [:key, :login, :ip_address, :description, :raw]
end
