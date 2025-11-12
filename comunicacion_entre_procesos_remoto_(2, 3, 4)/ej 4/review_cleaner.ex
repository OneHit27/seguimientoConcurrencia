defmodule ReviewCleaner do
  @stopwords ~w(el la los las un una unos unas de del y o que a en por para con es al se)

  def limpiar(%Review{id: id, texto: texto}) do
    # Simular trabajo de procesamiento de texto
    :timer.sleep(Enum.random(5..15))

    texto_limpio = texto
      |> downcase()
      |> quitar_tildes()
      |> quitar_stopwords()

    IO.puts("Review #{id} procesada")

    %{
      id: id,
      texto_original: texto,
      texto_limpio: texto_limpio,
      longitud_original: String.length(texto),
      longitud_limpio: String.length(texto_limpio)
    }
  end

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
end
