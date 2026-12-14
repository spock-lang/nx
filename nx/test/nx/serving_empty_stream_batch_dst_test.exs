defmodule Nx.ServingEmptyStreamBatchDstTest do
  use ExUnit.Case, async: true

  test "empty Nx.Batch in input stream is rejected and does not deadlock subsequent batched_run calls" do
    serving = Nx.Serving.new(fn _ -> fn b -> Nx.Defn.jit_apply(&Nx.multiply(&1, 2), [b]) end end)
    start_supervised!({Nx.Serving, name: :nx_empty_stream_dst, serving: serving, batch_size: 2, batch_timeout: 20})

    task0 =
      Task.async(fn ->
        Process.flag(:trap_exit, true)
        try do
          Nx.Serving.batched_run(:nx_empty_stream_dst, [Nx.Batch.new()])
        rescue
          _ -> :rejected
        catch
          _, _ -> :rejected
        end
      end)

    assert {:ok, :rejected} = Task.yield(task0, 200) || Task.shutdown(task0, :brutal_kill)
    Process.sleep(40)

    task1 = Task.async(fn -> Nx.Serving.batched_run(:nx_empty_stream_dst, Nx.Batch.stack([Nx.tensor(5)])) end)
    assert {:ok, result} = Task.yield(task1, 300) || (Task.shutdown(task1, :brutal_kill); :deadlocked)
    assert Nx.to_flat_list(result) == [10]
  end
end
