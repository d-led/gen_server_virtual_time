defmodule VirtualClock.Schedule do
  @moduledoc false
  # The scheduler's two rules, as functions, in one place:
  #
  #   * `due/2` — which event an advance to `target` may hand out. This is the
  #     horizon rule: an event at or before the target is due, one after it is
  #     not, and `:infinity` makes everything due.
  #   * `enqueue/2` and `flush/1` — the order of events due at the same instant.
  #     They are stored newest-first because prepending is cheap, so flushing
  #     reverses them: the first one scheduled is the first one delivered.
  #
  # They are pure, so the properties the clock promises for every input are
  # proved in `test/laws/schedule_laws_test.exs`; `VirtualScheduler` calls these
  # functions rather than restating the rules.

  @type earliest :: integer() | :empty

  @doc "The trigger time an advance to `target` may take, or nil when nothing is due."
  @spec due(earliest(), integer() | :infinity) :: integer() | nil
  def due(:empty, _target), do: nil
  def due(earliest, :infinity), do: earliest

  def due(earliest, target) when is_integer(earliest) and is_integer(target) do
    if earliest <= target, do: earliest, else: nil
  end

  @doc "Whether an event at `time` falls within an advance to `target`."
  @spec within?(integer(), integer() | :infinity) :: boolean()
  def within?(_time, :infinity), do: true
  def within?(time, target), do: time <= target

  @doc "Adds an event to the newest-first bucket its trigger time keeps."
  @spec enqueue([term()], term()) :: [term()]
  def enqueue(events, event), do: [event | events]

  @doc "The bucket in delivery order: first scheduled, first delivered."
  @spec flush([term()]) :: [term()]
  def flush(events), do: :lists.reverse(events)
end
