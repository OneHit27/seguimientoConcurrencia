defmodule NodoClienteReviews do
  @nodo_cliente :"cliente-reviews@localhost"
  @nodo_servidor :"servidor-reviews@localhost"
  @nombre_proceso :review_service

  def main() do
    IO.puts("CLIENTE DE REVIEWS INICIADO")
    iniciar_nodo(@nodo_cliente)

    case Node.connect(@nodo_servidor) do
      true ->
        IO.puts("Conectado exitosamente a #{@nodo_servidor}")

        reviews = [
          Review.crear(1, "La atención fue Excelente y el PRODUCTO fue muy BUENO"),
          Review.crear(2, "El envío tardó, pero la calidad es muy buena"),
          Review.crear(3, "ME ENCANTÓ el servicio, 100% recomendado!"),
          Review.crear(4, "La presentación del producto es genial"),
          Review.crear(5, "No me gustó para nada, muy mala calidad")
        ]

        IO.puts("Enviando #{length(reviews)} reviews al servidor...")
        ejecutar_lote(reviews)

      false ->
        IO.puts("No se pudo conectar al servidor #{@nodo_servidor}")
        IO.puts("Asegúrate de que el servidor esté ejecutándose")
    end
  end

  defp iniciar_nodo(nombre) do
    Node.start(nombre)
    Node.set_cookie(:my_cookie)
    IO.puts("Nodo cliente iniciado: #{Node.self()}")
  end

  defp ejecutar_lote(reviews) do
    enviar_tareas(reviews)
    recibir_respuestas(length(reviews))
  end

  defp enviar_tareas(reviews) do
    Enum.each(reviews, fn review ->
      IO.puts("Enviando review ##{review.id}...")
      send({@nombre_proceso, @nodo_servidor}, {self(), {:tarea, review}})
    end)

    # Enviar señal de fin
    send({@nombre_proceso, @nodo_servidor}, {self(), :fin})
    IO.puts("Todas las reviews enviadas, esperando respuestas...")
  end

  defp recibir_respuestas(0) do
    IO.puts("¡Todas las reviews han sido procesadas!")
  end

  defp recibir_respuestas(pendientes) do
    receive do
      :fin ->
        IO.puts("Señal de fin recibida del servidor")
        recibir_respuestas(pendientes)

      respuesta ->
        IO.puts("Review procesada recibida:")
        IO.inspect(respuesta)
        IO.puts("---")
        recibir_respuestas(pendientes - 1)

    after
      30000 ->  # Timeout de 30 segundos
        IO.puts("Timeout: No se recibieron más respuestas")
        IO.puts("Reviews pendientes: #{pendientes}")
    end
  end
end

# Cargar módulos necesarios
Code.require_file("review.ex", __DIR__)

# Iniciar cliente
NodoClienteReviews.main()
