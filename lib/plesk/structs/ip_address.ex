defmodule Plesk.IPAddress do
  @moduledoc "Server IP address record."

  @type t :: %__MODULE__{
          ip_address: String.t() | nil,
          netmask: String.t() | nil,
          type: String.t() | nil,
          interface: String.t() | nil,
          public_ip_address: String.t() | nil,
          ftp_ssl_certificate: String.t() | nil,
          ssl_certificate: String.t() | nil,
          status: String.t() | nil,
          raw: map() | nil
        }

  defstruct [
    :ip_address,
    :netmask,
    :type,
    :interface,
    :public_ip_address,
    :ftp_ssl_certificate,
    :ssl_certificate,
    :status,
    :raw
  ]
end
