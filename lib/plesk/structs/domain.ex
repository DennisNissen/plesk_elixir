defmodule Plesk.Domain do
  @moduledoc "Domain or webspace as returned by `/api/v2/domains`."

  @type t :: %__MODULE__{
          id: non_neg_integer() | nil,
          parent_id: non_neg_integer() | nil,
          name: String.t() | nil,
          ascii_name: String.t() | nil,
          base_domain_id: non_neg_integer() | nil,
          hosting_type: String.t() | nil,
          status: integer() | nil,
          guid: String.t() | nil,
          description: String.t() | nil,
          created: String.t() | nil,
          www_root: String.t() | nil,
          ipv4: [String.t()] | nil,
          ipv6: [String.t()] | nil,
          owner_login: String.t() | nil,
          plan: map() | nil,
          raw: map() | nil
        }

  defstruct [
    :id,
    :parent_id,
    :name,
    :ascii_name,
    :base_domain_id,
    :hosting_type,
    :status,
    :guid,
    :description,
    :created,
    :www_root,
    :ipv4,
    :ipv6,
    :owner_login,
    :plan,
    :raw
  ]
end
