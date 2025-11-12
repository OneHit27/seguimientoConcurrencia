defmodule Procesador do
  alias ReviewCleaner

  def procesar_secuencial(reviews) do
    Enum.map(reviews, fn r -> ReviewCleaner.limpiar(r) end)
  end

  def procesar_concurrente(reviews) do
    reviews
    |> Enum.map(fn r ->
      Task.async(fn -> ReviewCleaner.limpiar(r) end)
    end)
    |> Enum.map(&Task.await(&1, :infinity))
  end
end
