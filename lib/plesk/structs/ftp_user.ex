defmodule Plesk.FTPUser do
  @moduledoc "FTP user."

  @type t :: %__MODULE__{
          name: String.t() | nil,
          home: String.t() | nil,
          quota: integer() | nil,
          permissions: map() | nil,
          parent_domain: String.t() | nil,
          raw: map() | nil
        }

  defstruct [:name, :home, :quota, :permissions, :parent_domain, :raw]
end
