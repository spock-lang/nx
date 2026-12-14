defmodule Nx.ServingStartLinkValidationDstTest do
  use ExUnit.Case, async: true

  test "start_link/1 rejects non-positive batch_size, negative batch_timeout, and non-positive distribution_weight" do
    serving = Nx.Serving.new(fn _ -> fn b -> Nx.Defn.jit_apply(&Function.identity/1, [b]) end end)

    assert_raise ArgumentError, ~r/batch_size/, fn ->
      Nx.Serving.start_link(name: :nx_bad_bs, serving: serving, batch_size: 0)
    end

    assert_raise ArgumentError, ~r/batch_timeout/, fn ->
      Nx.Serving.start_link(name: :nx_bad_bt, serving: serving, batch_timeout: -1)
    end

    assert_raise ArgumentError, ~r/distribution_weight/, fn ->
      Nx.Serving.start_link(name: :nx_bad_dw, serving: serving, distribution_weight: 0)
    end
  end
end
