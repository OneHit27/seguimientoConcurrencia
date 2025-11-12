defmodule Precios do
  # Calcula el precio de un solo producto
  def calcular_precio(%Producto{nombre: n, precio_sin_iva: p, iva: iva}) do
    precio_final = p * (1 + iva)
    {n, precio_final}
  end

  # Secuencial
  def calcular_secuencial(productos) do
    Enum.map(productos, &calcular_precio/1)
  end

  # concurrente
  def calcular_concurrente(productos) do
    productos
    |> Enum.map(fn prod -> Task.async(fn -> calcular_precio(prod) end) end)
    |> Task.await_many()
  end

  # lista grande productos
  def lista_productos(n \\ 50_000) do
    Enum.map(1..n, fn i ->
      %Producto{
        nombre: "Producto_#{i}",
        stock: Enum.random(1..100),
        precio_sin_iva: Enum.random(10..1000),
        iva: Enum.random(5..19) / 100
      }
    end)
  end

  # calcula speedup
  def iniciar do
    productos = lista_productos()

    tiempo_secuencial =
      Benchmark.determinar_tiempo_ejecucion({Precios, :calcular_secuencial, [productos]})

    tiempo_concurrente =
      Benchmark.determinar_tiempo_ejecucion({Precios, :calcular_concurrente, [productos]})

    speedup =
      Benchmark.calcular_speedup(tiempo_concurrente, tiempo_secuencial)
      |> Float.round(2)

    IO.puts("Tiempo secuencial: #{tiempo_secuencial} ms")
    IO.puts("Tiempo concurrente: #{tiempo_concurrente} ms")
    IO.puts("Speedup: #{speedup}x\n")
  end
end

Precios.iniciar()
