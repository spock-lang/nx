defmodule Nx.ServingTerminatePtermDstTest do
  use ExUnit.Case, async: true

  test "stopping Nx.Serving erases its persistent_term entry" do
    serving = Nx.Serving.new(fn _ -> fn b -> Nx.Defn.jit_apply(&Function.identity/1, [b]) end end)
    {:ok, sup} = Nx.Serving.start_link(name: :nx_pterm_cleanup_dst, serving: serving, batch_size: 1)
    assert :persistent_term.get({Nx.Serving, :nx_pterm_cleanup_dst}, nil) != nil

    Supervisor.stop(sup)
    assert :persistent_term.get({Nx.Serving, :nx_pterm_cleanup_dst}, :erased) == :erased
  end
end
