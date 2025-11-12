defmodule NodoClienteCocina do
  @nodo_cliente :"cliente-cocina@localhost"
  @nodo_servidor :"servidor-cocina@localhost"
  @nombre_proceso :cocina_service

  def main() do
    IO.puts("CLIENTE DE COCINA INICIADO")
    iniciar_nodo(@nodo_cliente)

    case Node.connect(@nodo_servidor) do
      true ->
        IO.puts("Conectado exitosamente a #{@nodo_servidor}")

        ordenes = [
          Orden.crear(1, "Café Americano", 1000),
          Orden.crear(2, "Té Verde", 1500),
          Orden.crear(3, "Capuchino", 2000),
          Orden.crear(4, "Chocolate Caliente", 1200),
          Orden.crear(5, "Expreso", 800)
        ]

        IO.puts(" Enviando #{length(ordenes)} órdenes al servidor...")
        ejecutar_lote(ordenes)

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

  defp ejecutar_lote(ordenes) do
    enviar_tareas(ordenes)
    recibir_respuestas(length(ordenes))
  end

  defp enviar_tareas(ordenes) do
    Enum.each(ordenes, fn orden ->
      IO.puts("Enviando orden ##{orden.id}...")
      send({@nombre_proceso, @nodo_servidor}, {self(), {:tarea, orden}})
    end)

    # Enviar señal de fin
    send({@nombre_proceso, @nodo_servidor}, {self(), :fin})
    IO.puts("Todas las órdenes enviadas, esperando respuestas...")
  end

  defp recibir_respuestas(0) do
    IO.puts("¡Todas las órdenes han sido procesadas!")
  end

  defp recibir_respuestas(pendientes) do
    receive do
      :fin ->
        IO.puts("Señal de fin recibida del servidor")
        recibir_respuestas(pendientes)

      respuesta ->
        IO.puts("Respuesta recibida:")
        IO.inspect(respuesta)
        IO.puts("---")
        recibir_respuestas(pendientes - 1)

    after
      30000 ->  # Timeout de 30 segundos
        IO.puts("Timeout: No se recibieron más respuestas")
        IO.puts("Órdenes pendientes: #{pendientes}")
    end
  end
end

# Cargar el módulo Orden
Code.require_file("orden.ex", __DIR__)

# Iniciar cliente
NodoClienteCocina.main()
