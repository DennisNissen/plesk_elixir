# Elixir Plesk API Client

Elixir client for the [Plesk Obsidian](https://docs.plesk.com/en-US/obsidian/)
admin API.

- Covers the JSON **REST API v2** (`/api/v2`) and the legacy **XML-API**
  (`/enterprise/control/agent.php`).
- Returns plain structs, not anonymous maps — every resource has a typed
  representation under the `Plesk.*` namespace.
- Ships a built-in mock adapter (`Plesk.HTTP.Mock`) and a convenience
  helper (`Plesk.Test.MockServer`) for downstream tests.
- Pluggable HTTP layer (the default is [`Req`](https://hex.pm/packages/req))
  via the `Plesk.HTTP` behaviour.

## Requirements

- Elixir 1.17+
- Erlang/OTP 26+

CI exercises Elixir 1.17, 1.18, and 1.19.

## Installation

This library is not published to Hex. Pull it from GitHub by tag:

```elixir
def deps do
  [
    {:plesk, git: "https://github.com/dennisnissen/plesk_elixir.git", tag: "v0.2.0"}
  ]
end
```

To track the default branch instead of a tag, replace `tag:` with `branch: "main"`.

## Configuration

```elixir
client =
  Plesk.Client.new(
    base_url: "https://plesk.example.com:8443",
    api_key: System.fetch_env!("PLESK_API_KEY")
  )
```

### Authentication

| Mechanism      | Header sent                     | Build with               |
| -------------- | ------------------------------- | ------------------------ |
| API key (rec.) | `X-API-Key: <key>`              | `api_key: "..."`         |
| Basic auth     | `Authorization: Basic <base64>` | `username:`, `password:` |
| XML secret key | `KEY: <key>` (legacy XML-API)   | `xml_secret: "..."`      |

To mint an API key the first time (from a basic-auth-authenticated client):

```elixir
{:ok, %Plesk.APIKey{key: key}} = Plesk.create_api_key(client)
```

## Usage

```elixir
# Server info
{:ok, %Plesk.ServerInfo{hostname: host}} = Plesk.server_info(client)

# List domains, optionally filtered by name
{:ok, domains} = Plesk.list_domains(client, name: "example.com")

# Create a domain (webspace)
{:ok, %Plesk.Domain{id: id}} =
  Plesk.create_domain(client, %{
    name: "new.example.com",
    hosting_type: "virtual",
    owner_client: %{login: "alice"},
    ip_addresses: ["203.0.113.10"],
    plan_name: "Basic"
  })

# Manage DNS (filter is the domain name, matching the REST API spec)
{:ok, _records} = Plesk.list_dns_records(client, "new.example.com")
{:ok, _record}  = Plesk.create_dns_record(client, %{
  domain_id: id, type: "A", host: "@", value: "203.0.113.10"
})

# Customers
{:ok, _customer} = Plesk.create_customer(client, %{
  name: "Alice Doe", login: "alice", email: "alice@example.com",
  password: "s3cret"
})

# Databases (filter by domain name)
{:ok, _databases} = Plesk.list_databases(client, domain: "new.example.com")

# CLI escape hatch for utilities not covered by REST
{:ok, %Plesk.CLIResult{stdout: out}} =
  Plesk.cli(client, "service_plan", ["--list"])

# Legacy XML-API (only when needed)
packet = ~s(<packet><server><get><stat/></get></server></packet>)
{:ok, parsed_map} = Plesk.XML.request(client, packet)
```

### Resource map

| Resource             | Module                    | Backend                                    |
| -------------------- | ------------------------- | ------------------------------------------ |
| Server info          | `Plesk.API.Server`        | REST `/server`                             |
| API keys             | `Plesk.API.Auth`          | REST `/auth/keys`                          |
| Customers / users    | `Plesk.API.Clients`       | REST `/clients`                            |
| Domains / webspaces  | `Plesk.API.Domains`       | REST `/domains`                            |
| DNS records          | `Plesk.API.DNS`           | REST `/dns/records`                        |
| IP addresses         | `Plesk.API.IPs`           | REST `/ip`                                 |
| Databases            | `Plesk.API.Databases`     | REST `/databases`                          |
| Database users       | `Plesk.API.DBUsers`       | REST `/dbusers`                            |
| FTP users            | `Plesk.API.FTPUsers`      | REST `/ftpusers`                           |
| Service plans        | `Plesk.API.ServicePlans`  | REST `/cli/service_plan/call`              |
| Subscriptions        | `Plesk.API.Subscriptions` | REST `/domains` + `/cli/subscription/call` |
| Mail                 | `Plesk.API.Mail`          | REST `/cli/mail/call`                      |
| Extensions           | `Plesk.API.Extensions`    | REST `/cli/extension/call`                 |
| Generic CLI passthru | `Plesk.API.CLI`           | REST `/cli/<utility>/call`                 |
| Legacy XML-API       | `Plesk.XML`               | `/enterprise/control/agent.php`            |

## Testing

The library ships with two layers of mocking:

### 1. The library's own tests

`Plesk.HTTP.Mock` is an in-process adapter that lets you queue handlers per
`{method, path}`:

```elixir
defmodule MyAppTest do
  use ExUnit.Case
  alias Plesk.Test.MockServer

  setup do
    MockServer.start()
    :ok
  end

  test "fetches the right domain" do
    client = MockServer.client()

    MockServer.expect(:get, "/api/v2/domains/1", fn _req ->
      {200, %{"id" => 1, "name" => "example.com"}}
    end)

    assert {:ok, %Plesk.Domain{name: "example.com"}} = Plesk.get_domain(client, 1)
  end
end
```

Handlers return one of:

- `{status, body}` — body is encoded as JSON if it's a map or list.
- `{status, headers, body}` — full control.
- `{:error, reason}` — simulate a transport failure (yields `Plesk.Error{reason: ...}`).

Expectations are isolated per test pid, so tests can run with `async: false`
safely.

### 2. The real HTTP adapter with `Req.Test`

If you'd rather drive the real `Plesk.HTTP.Req` adapter (and exercise URL
building, header encoding, etc. for free) pass a stub through `adapter_opts`:

```elixir
Req.Test.stub(MyApp.Stub, fn conn ->
  Req.Test.json(conn, %{"hostname" => "fake"})
end)

client =
  Plesk.Client.new(
    base_url: "http://example",
    api_key: "x",
    adapter_opts: [plug: {Req.Test, MyApp.Stub}]
  )
```

## Pluggable HTTP

Implement `Plesk.HTTP` if you need to plug in a different HTTP client:

```elixir
defmodule MyAdapter do
  @behaviour Plesk.HTTP

  def request(_client, %{method: _, url: _, headers: _, body: _, query: _}) do
    {:ok, %{status: 200, headers: [], body: %{}}}
  end
end

Plesk.Client.new(base_url: "...", api_key: "...", adapter: MyAdapter)
```

## Disclaimer

This library was created with the help of AI and is provided **as is**, without
warranty of any kind. It has not been battle-tested in production environments.
Review the code, run your own tests against your Plesk installation, and
validate behaviour for your use case before relying on it in production.

## License

MIT — see `LICENSE`.
