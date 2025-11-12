defmodule Procesador do
  alias ReviewCleaner

  def procesar_secuencial(reviews) do
    Enum.map(reviews, &ReviewCleaner.limpiar/1)
  end

  def procesar_concurrente(reviews) do
    reviews
    |> Enum.map(fn review ->
      Task.async(fn -> ReviewCleaner.limpiar(review) end)
    end)
    |> Enum.map(&Task.await(&1, :infinity))
  end
end
