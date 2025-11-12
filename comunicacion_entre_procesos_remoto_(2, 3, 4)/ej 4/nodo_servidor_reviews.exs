defmodule NodoServidorReviews do
  @nodo_servidor :"servidor-reviews@localhost"
  @nombre_proceso :review_service

  def main() do
    IO.puts("SERVIDOR DE PROCESSAMIENTO DE REVIEWS INICIADO")
    iniciar_nodo(@nodo_servidor)
    registrar_servicio(@nombre_proceso)
    procesar_mensajes()
  end

  defp iniciar_nodo(nombre) do
    Node.start(nombre)
    Node.set_cookie(:my_cookie)
    IO.puts("Nodo servidor iniciado: #{Node.self()}")
  end

  defp registrar_servicio(nombre_servicio_local) do
    Process.register(self(), nombre_servicio_local)
    IO.puts("Servicio registrado como: #{nombre_servicio_local}")
  end

  defp procesar_mensajes() do
    receive do
      {productor, {:tarea, review}} ->
        IO.puts("Procesando review ##{review.id}...")

        # Asegurarse que los módulos estén cargados
        require Review
        require ReviewCleaner
        resultado = ReviewCleaner.limpiar(review)

        send(productor, resultado)
        IO.puts("Review ##{review.id} procesada y enviada")
        procesar_mensajes()

      {productor, :fin} ->
        IO.puts("Recibida señal de fin")
        send(productor, :fin)

      {productor, otro} ->
        IO.puts("Mensaje desconocido: #{inspect(otro)}")
        send(productor, {:error, "Mensaje desconocido: #{inspect(otro)}"})
        procesar_mensajes()
    end
  end
end

# Cargar módulos necesarios
Code.require_file("review.ex", __DIR__)
Code.require_file("review_cleaner.ex", __DIR__)

# Iniciar servidor
NodoServidorReviews.main()
