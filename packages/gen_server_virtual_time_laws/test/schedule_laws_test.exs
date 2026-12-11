defmodule ScheduleLawsTest do
  @moduledoc """
  The properties `VirtualClock.Schedule` promises for *every* input, not just
  the examples its unit tests happen to pick.

  Two questions are answered here:

    * the horizon: an advance to `target` hands out an event at or before it,
      withholds one after it, and never withholds an event a nearer advance
      already handed out;
    * the horizon test: `due/2` hands out an event exactly when `within?/2`
      admits it, and a farther horizon never rejects one a nearer horizon
      admitted;
    * the order at one instant: events due at the same time fire in the order
      they were scheduled.

  The laws run like any ExUnit test and are proved by Lean. Run them from this
  project, which owns the Lynx dependency: `mix test` (or `mix test --only laws`).
  """
  use ExUnit.Case, async: true
  use Lynx.Case

  alias VirtualClock.Schedule

  laws "horizon" do
    # An event at or before the target is due.
    law(due_event_is_returned(earliest, target),
      requires: is_integer(earliest) and is_integer(target) and earliest <= target,
      expects: Schedule.due(earliest, target) == earliest,
      proof: ~LEAN"""
      cases earliest <;> cases target <;>
        simp_all [Elixir.ScheduleLawsTest.«due_event_is_returned:ensures/2»,
                  Elixir.ScheduleLawsTest.«due_event_is_returned:requires/2»,
                  Elixir.VirtualClock.Schedule.«due/2»,
                  Erlang.erlang.«is_integer/1», Erlang.erlang.«==/2»] <;>
        (try split) <;> simp_all [Erlang.erlang.«==/2»] <;> (try omega)
      """
    )

    # An event after the target is withheld.
    law(future_event_is_withheld(earliest, target),
      requires: is_integer(earliest) and is_integer(target) and target < earliest,
      expects: Schedule.due(earliest, target) == nil,
      proof: ~LEAN"""
      cases earliest <;> cases target <;>
        simp_all [Elixir.ScheduleLawsTest.«future_event_is_withheld:ensures/2»,
                  Elixir.ScheduleLawsTest.«future_event_is_withheld:requires/2»,
                  Elixir.VirtualClock.Schedule.«due/2»,
                  Erlang.erlang.«is_integer/1», Erlang.erlang.«==/2»] <;>
        (try split) <;> simp_all <;> (try omega)
      """
    )

    # An infinite horizon makes the earliest event due, whatever it is.
    law(infinity_hands_out_the_earliest(earliest),
      requires: is_integer(earliest),
      expects: Schedule.due(earliest, :infinity) == earliest,
      proof: ~LEAN"""
      cases earliest <;>
        simp_all [Elixir.ScheduleLawsTest.«infinity_hands_out_the_earliest:ensures/1»,
                  Elixir.ScheduleLawsTest.«infinity_hands_out_the_earliest:requires/1»,
                  Elixir.VirtualClock.Schedule.«due/2»,
                  Erlang.erlang.«is_integer/1», Erlang.erlang.«==/2»]
      """
    )

    # Advancing further never withholds an event a nearer advance handed out.
    law(a_larger_target_never_withholds(earliest, small, large),
      requires:
        is_integer(earliest) and is_integer(small) and is_integer(large) and
          earliest <= small and small <= large,
      expects: Schedule.due(earliest, large) == earliest,
      proof: ~LEAN"""
      cases earliest <;> cases small <;> cases large <;>
        simp_all [Elixir.ScheduleLawsTest.«a_larger_target_never_withholds:ensures/3»,
                  Elixir.ScheduleLawsTest.«a_larger_target_never_withholds:requires/3»,
                  Elixir.VirtualClock.Schedule.«due/2»,
                  Erlang.erlang.«is_integer/1», Erlang.erlang.«==/2»] <;>
        (try split) <;> simp_all <;> (try omega)
      """
    )

    # The two halves of the horizon test agree: `due/2` hands the event out
    # exactly when `within?/2` admits it...
    law(due_hands_out_what_within_admits(earliest, target),
      requires:
        is_integer(earliest) and is_integer(target) and
          Schedule.within?(earliest, target) == true,
      expects: Schedule.due(earliest, target) == earliest,
      proof: ~LEAN"""
      cases earliest <;> cases target <;>
        simp_all [Elixir.ScheduleLawsTest.«due_hands_out_what_within_admits:ensures/2»,
                  Elixir.ScheduleLawsTest.«due_hands_out_what_within_admits:requires/2»,
                  Elixir.VirtualClock.Schedule.«due/2»,
                  Elixir.VirtualClock.Schedule.«within?/2»,
                  Erlang.erlang.«is_integer/1», Erlang.erlang.«==/2»] <;>
        (try split) <;> simp_all <;> (try omega)
      """
    )

    # ... and withholds it exactly when it does not.
    law(due_withholds_what_within_rejects(earliest, target),
      requires:
        is_integer(earliest) and is_integer(target) and
          Schedule.within?(earliest, target) == false,
      expects: Schedule.due(earliest, target) == nil,
      proof: ~LEAN"""
      cases earliest <;> cases target <;>
        simp_all [Elixir.ScheduleLawsTest.«due_withholds_what_within_rejects:ensures/2»,
                  Elixir.ScheduleLawsTest.«due_withholds_what_within_rejects:requires/2»,
                  Elixir.VirtualClock.Schedule.«due/2»,
                  Elixir.VirtualClock.Schedule.«within?/2»,
                  Erlang.erlang.«is_integer/1», Erlang.erlang.«==/2»] <;>
        (try split) <;> simp_all <;> (try omega)
      """
    )

    # A farther horizon never rejects an event a nearer horizon admitted.
    law(within_is_monotone_in_target(time, near, far),
      requires:
        is_integer(time) and is_integer(near) and is_integer(far) and
          near <= far and Schedule.within?(time, near) == true,
      expects: Schedule.within?(time, far) == true,
      proof: ~LEAN"""
      cases time <;> cases near <;> cases far <;>
        simp_all [Elixir.ScheduleLawsTest.«within_is_monotone_in_target:ensures/3»,
                  Elixir.ScheduleLawsTest.«within_is_monotone_in_target:requires/3»,
                  Elixir.VirtualClock.Schedule.«within?/2»,
                  Erlang.erlang.«is_integer/1», Erlang.erlang.«==/2»] <;>
        (try split) <;> (try simp_all) <;> (try omega)
      """
    )
  end

  laws "same instant" do
    # The first event scheduled at an instant is the first one delivered.
    law(first_scheduled_is_first_delivered(first, second),
      expects:
        Schedule.flush(Schedule.enqueue(Schedule.enqueue([], first), second)) ==
          [first, second],
      proof: ~LEAN"""
      simp [Elixir.ScheduleLawsTest.«first_scheduled_is_first_delivered:ensures/2»,
            Elixir.VirtualClock.Schedule.«enqueue/2»,
            Elixir.VirtualClock.Schedule.«flush/1»,
            Erlang.lists.«reverse/1»]
      """
    )
  end
end
