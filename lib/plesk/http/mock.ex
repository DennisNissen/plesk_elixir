defmodule Plesk.HTTP.Mock do
  @moduledoc """
  In-process HTTP adapter for tests.

  Expectations are stored per-process (via `:persistent_term` keyed by the test
  pid) so concurrent tests do not interfere.

      setup do
        Plesk.HTTP.Mock.start_link()
        :ok
      end

      test "lists domains" do
        Plesk.HTTP.Mock.expect(:get, "/api/v2/domains", fn _req ->
          {200, %{"domains" => []}}
        end)

        client = Plesk.Client.new(
          base_url: "http://plesk.test",
          api_key: "x",
          adapter: Plesk.HTTP.Mock
        )

        assert {:ok, []} = Plesk.API.Domains.list(client)
      end

  The handler receives the full `request` map (see `Plesk.HTTP`) and returns
  one of:

    * `{status, body}` — body is JSON-encoded automatically if it's a map/list.
    * `{status, headers, body}`
    * `{:error, reason}` — simulate a transport error.
  """

  @behaviour Plesk.HTTP

  @typedoc "Handler invoked when a matching request comes in."
  @type handler ::
          (Plesk.HTTP.request() ->
             {non_neg_integer(), term()}
             | {non_neg_integer(), [{String.t(), String.t()}], term()}
             | {:error, term()})

  @doc """
  Start the agent that holds expectations. Safe to call multiple times.

  Uses an unlinked `Agent.start/2` so the singleton survives across the
  individual test processes that call it from `setup`. The agent lives for
  the lifetime of the test VM.
  """
  @spec start_link() :: {:ok, pid()} | {:error, term()}
  def start_link do
    case Agent.start(fn -> %{} end, name: __MODULE__) do
      {:ok, pid} -> {:ok, pid}
      {:error, {:already_started, pid}} -> {:ok, pid}
      other -> other
    end
  end

  @doc """
  Clear expectations registered by the current process.

  Use `reset_all/0` to wipe expectations across every pid (e.g. between
  unrelated suites). The per-pid default makes `reset/0` safe to call in
  `setup` blocks even when tests run concurrently.
  """
  @spec reset() :: :ok
  def reset do
    ensure_started()
    pid = self()

    Agent.update(__MODULE__, fn state ->
      for {{owner, _, _} = key, value} <- state,
          owner != pid,
          into: %{},
          do: {key, value}
    end)
  end

  @doc "Clear ALL registered expectations across every pid."
  @spec reset_all() :: :ok
  def reset_all do
    ensure_started()
    Agent.update(__MODULE__, fn _ -> %{} end)
  end

  @doc """
  Register a handler for a `method`+`path` pair.

  Multiple handlers may be queued for the same key; they are consumed FIFO.
  """
  @spec expect(atom(), String.t(), handler()) :: :ok
  def expect(method, path, handler) when is_function(handler, 1) do
    ensure_started()
    key = {self(), normalize(method), path}

    Agent.update(__MODULE__, fn state ->
      Map.update(state, key, [handler], &(&1 ++ [handler]))
    end)
  end

  @impl Plesk.HTTP
  def request(_client, %{method: method, url: url} = req) do
    path = URI.parse(url).path || "/"
    key = lookup_key(method, path)

    case pop_handler(key) do
      {:ok, handler} ->
        handler.(req) |> finalize_response()

      :error ->
        {:error,
         "Plesk.HTTP.Mock: no expectation set for #{String.upcase(to_string(method))} #{path}"}
    end
  end

  defp lookup_key(method, path) do
    pid = caller_pid()
    {pid, normalize(method), path}
  end

  # Walk the caller chain so tests can spawn helper tasks that still see the
  # expectations registered by the test process. Skip dead pids to avoid an
  # Agent.get for cleaned-up tests.
  defp caller_pid do
    [self() | Process.get(:"$callers", [])]
    |> Enum.find(&(Process.alive?(&1) and has_expectations?(&1)))
    |> case do
      nil -> self()
      pid -> pid
    end
  end

  defp has_expectations?(pid) do
    ensure_started()

    Agent.get(__MODULE__, fn state ->
      Enum.any?(state, fn {{owner, _, _}, _} -> owner == pid end)
    end)
  end

  defp pop_handler(key) do
    Agent.get_and_update(__MODULE__, fn state ->
      case Map.get(state, key, []) do
        [] -> {:error, state}
        [h | rest] -> {{:ok, h}, Map.put(state, key, rest)}
      end
    end)
  end

  defp finalize_response({:error, _} = err), do: err

  defp finalize_response({status, body}) when is_integer(status) do
    finalize_response({status, [{"content-type", "application/json"}], body})
  end

  defp finalize_response({status, headers, body}) when is_integer(status) and is_list(headers) do
    {body, headers} = encode_body(body, headers)
    {:ok, %{status: status, headers: headers, body: body}}
  end

  defp finalize_response(other) do
    raise ArgumentError,
          "Plesk.HTTP.Mock handler must return {status, body}, {status, headers, body}, " <>
            "or {:error, reason}; got: #{inspect(other)}"
  end

  # Adapters normally decode JSON for the caller, so we return the decoded
  # value as-is. Headers signal JSON content-type for consistency.
  defp encode_body(body, headers) when is_map(body) or is_list(body),
    do: {body, ensure_json_header(headers)}

  defp encode_body(body, headers), do: {body, headers}

  defp ensure_json_header(headers) do
    if Enum.any?(headers, fn {k, _} -> String.downcase(k) == "content-type" end) do
      headers
    else
      [{"content-type", "application/json"} | headers]
    end
  end

  defp normalize(method) when is_atom(method), do: method

  defp normalize(method) when is_binary(method),
    do: method |> String.downcase() |> String.to_existing_atom()

  # start_link/0 already handles `{:already_started, _}`, so calling it
  # unconditionally is race-free.
  defp ensure_started, do: start_link()
end
