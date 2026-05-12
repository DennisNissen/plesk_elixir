defmodule Plesk.MailAccount do
  @moduledoc "Mailbox / mail account on a domain."

  @type t :: %__MODULE__{
          name: String.t() | nil,
          domain: String.t() | nil,
          mailbox: boolean() | nil,
          mailbox_quota: integer() | nil,
          aliases: [String.t()] | nil,
          auto_responder: map() | nil,
          forwarding: map() | nil,
          raw: map() | nil
        }

  defstruct [
    :name,
    :domain,
    :mailbox,
    :mailbox_quota,
    :aliases,
    :auto_responder,
    :forwarding,
    :raw
  ]
end
