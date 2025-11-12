defmodule ReviewCleaner do
  @stopwords ~w(el la los las un una unos unas de del y o que a en por para con es al se)

  def limpiar(%Review{id: id, texto: texto}) do
    :timer.sleep(Enum.random(5..15))

    texto
    |> downcase()
    |> quitar_tildes()
    |> quitar_stopwords()
    |> resumen(id)
  end

  # --- helpers privados ---
  defp downcase(texto), do: String.downcase(texto)

  defp quitar_tildes(texto) do
   texto
    |> :unicode.characters_to_nfd_binary()
    |> String.replace(~r/\p{Mn}/u, "")
  end

  defp quitar_stopwords(texto) do
    texto
    |> String.split()
    |> Enum.reject(&(&1 in @stopwords))
    |> Enum.join(" ")
  end

  defp resumen(texto_limpio, id) do
    {id, texto_limpio}
  end
end
