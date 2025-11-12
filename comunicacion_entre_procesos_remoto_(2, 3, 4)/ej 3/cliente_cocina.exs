defmodule NodoClienteCocina do
  @nodo_cliente :"cliente-cocina@localhost"
  @nodo_servidor :"servidor-cocina@localhost"
  @nombre_proceso :cocina_service

  def main() do
    IO.puts("CLIENTE DE COCINA INICIADO")
    iniciar_nodo(@nodo_cliente)

    case Node.connect(@nodo_servidor) do
      true ->
        ordenes = [
          Orden.crear(1, "Café", 1000),
          Orden.crear(2, "Té", 1500),
          Orden.crear(3, "Capuchino", 2000),
          Orden.crear(4, "Chocolate", 1200),
          Orden.crear(5, "Expreso", 800)
        ]
        ejecutar_lote(ordenes)
      false -> IO.puts("No se pudo conectar al servidor.")
    end
  end

  defp iniciar_nodo(nombre) do
    Node.start(nombre)
    Node.set_cookie(:my_cookie)
  end

  defp ejecutar_lote(ordenes) do
    enviar_tareas(ordenes)
    recibir_respuestas()
  end

  defp enviar_tareas(ordenes) do
    Enum.each(ordenes, fn orden ->
      send({@nombre_proceso, @nodo_servidor}, {self(), {:tarea, orden}})
    end)

    send({@nombre_proceso, @nodo_servidor}, {self(), :fin})
  end

  defp recibir_respuestas() do
    receive do
      :fin ->
        IO.puts("Lote de órdenes completado.")
      respuesta ->
        IO.inspect(respuesta, label: "Orden Recibida")
        recibir_respuestas()
    end
  end
end

# Cargar la definición del struct Orden para poder enviarlo
Code.require_file("orden.ex", __DIR__)
NodoClienteCocina.main()
