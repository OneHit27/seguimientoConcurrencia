
defmodule NodoClienteReportes do
  @nodo_cliente :"cliente-reportes@localhost"
  @nodo_servidor :"servidor-reportes@localhost"
  @nombre_proceso :reporte_service

  def main() do
    IO.puts("CLIENTE DE REPORTES INICIADO")
    iniciar_nodo(@nodo_cliente)

    case Node.connect(@nodo_servidor) do
      true ->
        sucursales = [
          Sucursal.crear(1, [100, 200, 150, 80]),
          Sucursal.crear(2, [120, 180, 90, 160]),
          Sucursal.crear(3, [300, 250, 100, 120]),
          Sucursal.crear(4, [80, 60, 110, 95]),
          Sucursal.crear(5, [200, 210, 190, 220])
        ]
        ejecutar_lote(sucursales)
      false -> IO.puts("No se pudo conectar al servidor.")
    end
  end

  defp iniciar_nodo(nombre) do
    Node.start(nombre)
    Node.set_cookie(:my_cookie)
  end

  defp ejecutar_lote(sucursales) do
    enviar_tareas(sucursales)
    recibir_respuestas()
  end

  defp enviar_tareas(sucursales) do
    Enum.each(sucursales, fn sucursal ->
      send({@nombre_proceso, @nodo_servidor}, {self(), {:tarea, sucursal}})
    end)

    send({@nombre_proceso, @nodo_servidor}, {self(), :fin})
  end

  defp recibir_respuestas() do
    receive do
      :fin ->
        IO.puts("Lote de reportes completado.")
      respuesta ->
        IO.inspect(respuesta, label: "Reporte Recibido")
        recibir_respuestas()
    end
  end
end

# Cargar la definicion del struct Sucursal para poder enviarlo
Code.require_file("sucursal.ex", __DIR__)
NodoClienteReportes.main()
