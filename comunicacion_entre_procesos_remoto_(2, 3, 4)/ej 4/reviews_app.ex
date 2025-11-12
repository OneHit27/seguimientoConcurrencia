defmodule ReviewsApp do
  alias Procesador
  alias BenchmarkSimple

  def correr(reviews) do
    t1 = BenchmarkSimple.tiempo({Procesador, :procesar_secuencial, [reviews]})
    t2 = BenchmarkSimple.tiempo({Procesador, :procesar_concurrente, [reviews]})

    IO.puts BenchmarkSimple.mensaje(t1, t2)
  end
end
