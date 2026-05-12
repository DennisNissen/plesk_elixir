defmodule Plesk.ServerInfo do
  @moduledoc "Information returned by `GET /api/v2/server`."

  @type t :: %__MODULE__{
          platform: String.t() | nil,
          hostname: String.t() | nil,
          guid: String.t() | nil,
          panel_version: String.t() | nil,
          panel_revision: String.t() | nil,
          panel_build_date: String.t() | nil,
          extras: map() | nil,
          raw: map() | nil
        }

  defstruct [
    :platform,
    :hostname,
    :guid,
    :panel_version,
    :panel_revision,
    :panel_build_date,
    :extras,
    :raw
  ]
end
