defmodule Plesk.CLIResult do
  @moduledoc "Result of `POST /api/v2/cli/<utility>/call`."

  @type t :: %__MODULE__{
          code: integer() | nil,
          stdout: String.t() | nil,
          stderr: String.t() | nil,
          raw: map() | nil
        }

  defstruct [:code, :stdout, :stderr, :raw]
end
