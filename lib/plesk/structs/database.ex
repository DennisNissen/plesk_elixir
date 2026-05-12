defmodule Plesk.Database do
  @moduledoc "Database object."

  @type t :: %__MODULE__{
          id: non_neg_integer() | nil,
          name: String.t() | nil,
          type: String.t() | nil,
          parent_domain: String.t() | nil,
          parent_domain_id: non_neg_integer() | nil,
          server_id: non_neg_integer() | nil,
          default_user_id: non_neg_integer() | nil,
          raw: map() | nil
        }

  defstruct [
    :id,
    :name,
    :type,
    :parent_domain,
    :parent_domain_id,
    :server_id,
    :default_user_id,
    :raw
  ]
end
