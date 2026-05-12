defmodule Plesk.Subscription do
  @moduledoc "Subscription (webspace + plan binding)."

  @type t :: %__MODULE__{
          id: non_neg_integer() | nil,
          name: String.t() | nil,
          owner_login: String.t() | nil,
          plan_name: String.t() | nil,
          plan_guid: String.t() | nil,
          status: integer() | nil,
          ip_addresses: [String.t()] | nil,
          domains: [String.t()] | nil,
          raw: map() | nil
        }

  defstruct [
    :id,
    :name,
    :owner_login,
    :plan_name,
    :plan_guid,
    :status,
    :ip_addresses,
    :domains,
    :raw
  ]
end
