defmodule Plesk.DBUser do
  @moduledoc "Database user."

  @type t :: %__MODULE__{
          id: non_neg_integer() | nil,
          login: String.t() | nil,
          database_id: non_neg_integer() | nil,
          role: String.t() | nil,
          access_hosts: [String.t()] | nil,
          raw: map() | nil
        }

  defstruct [:id, :login, :database_id, :role, :access_hosts, :raw]
end
