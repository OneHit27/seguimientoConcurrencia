defmodule Main do
  def main do
    reviews = [
      Review.crear(1, "La atención fue Excelente y el PRODUCTO fue muy BUENO"),
      Review.crear(2, "El envío tardó, pero la calidad es muy buena"),
      Review.crear(3, "ME ENCANTÓ el servicio, 100% recomendado!"),
      Review.crear(4, "La presentación del producto es genial")
    ]

    {t1, _} =
    BenchmarkSimple.medir({Procesador, :procesar_secuencial, [reviews]})

    {t2, _} =
    BenchmarkSimple.medir({Procesador, :procesar_concurrente, [reviews]})

    IO.puts("Tiempo secuencial: #{t1} µs")
    IO.puts("Tiempo concurrente: #{t2} µs")
    IO.puts("Speedup: #{Float.round(t1 / t2, 2)}x")
  end
end

Main.main()
