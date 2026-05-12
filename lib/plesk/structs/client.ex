defmodule Plesk.Customer do
  @moduledoc """
  A Plesk customer / reseller / additional user account.

  Returned from `/api/v2/clients`. Named `Customer` to avoid clashing with the
  configuration struct `Plesk.Client`.
  """

  @type t :: %__MODULE__{
          id: non_neg_integer() | nil,
          guid: String.t() | nil,
          name: String.t() | nil,
          company: String.t() | nil,
          login: String.t() | nil,
          email: String.t() | nil,
          phone: String.t() | nil,
          fax: String.t() | nil,
          address: String.t() | nil,
          city: String.t() | nil,
          state: String.t() | nil,
          zip: String.t() | nil,
          country: String.t() | nil,
          locale: String.t() | nil,
          type: String.t() | nil,
          status: integer() | nil,
          external_id: String.t() | nil,
          owner_login: String.t() | nil,
          description: String.t() | nil,
          raw: map() | nil
        }

  defstruct [
    :id,
    :guid,
    :name,
    :company,
    :login,
    :email,
    :phone,
    :fax,
    :address,
    :city,
    :state,
    :zip,
    :country,
    :locale,
    :type,
    :status,
    :external_id,
    :owner_login,
    :description,
    :raw
  ]
end
