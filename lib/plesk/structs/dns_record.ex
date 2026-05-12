defmodule Plesk.DNSRecord do
  @moduledoc "A single DNS record on a domain."

  @type t :: %__MODULE__{
          id: non_neg_integer() | nil,
          domain_id: non_neg_integer() | nil,
          type: String.t() | nil,
          host: String.t() | nil,
          value: String.t() | nil,
          opt: String.t() | nil,
          ttl: non_neg_integer() | nil,
          raw: map() | nil
        }

  defstruct [:id, :domain_id, :type, :host, :value, :opt, :ttl, :raw]
end
