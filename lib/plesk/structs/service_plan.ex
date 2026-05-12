defmodule Plesk.ServicePlan do
  @moduledoc "Service plan (hosting plan)."

  @type t :: %__MODULE__{
          id: non_neg_integer() | nil,
          guid: String.t() | nil,
          name: String.t() | nil,
          owner_login: String.t() | nil,
          raw: map() | nil
        }

  defstruct [:id, :guid, :name, :owner_login, :raw]
end
