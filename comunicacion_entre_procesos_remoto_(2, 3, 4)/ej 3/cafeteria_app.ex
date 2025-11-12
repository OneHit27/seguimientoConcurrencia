defmodule CafeteriaApp do
  alias Cocina
  alias Benchmark

  def correr(ordenes) do
    t1 = Benchmark.tiempo({Cocina, :procesar_secuencial, [ordenes]})
    t2 = Benchmark.tiempo({Cocina, :procesar_concurrente, [ordenes]})

    IO.puts Benchmark.mensaje(t1, t2)
  end
end
