defmodule NodoCliente do
  @nodo_cliente :"cliente@192.168.137.239"
  @nodo_servidor :"servidor@192.168.137.1"
  @nombre_proceso :backoffice_service

  @lote [:reindex, :purge_cache, :build_sitemap, :send_emails, :clean_logs]

  def main() do
    IO.puts("CLIENTE BACKOFFICE INICIADO")
    iniciar_nodo(@nodo_cliente)

    case Node.connect(@nodo_servidor) do
      true -> ejecutar_lote()
      false -> IO.puts("No se pudo conectar al servidor.")
    end
  end

  defp iniciar_nodo(nombre) do
    Node.start(nombre)
    Node.set_cookie(:my_cookie)
  end

  defp ejecutar_lote() do
    enviar_tareas()
    recibir_respuestas()
  end

  defp enviar_tareas() do
    Enum.each(@lote, fn tarea ->
      send({@nombre_proceso, @nodo_servidor}, {self(), {:tarea, tarea}})
    end)

    send({@nombre_proceso, @nodo_servidor}, {self(), :fin})
  end

  defp recibir_respuestas() do
    receive do
      :fin ->
        IO.puts("Lote completado.")
      respuesta ->
        IO.inspect(respuesta, label: "Respuesta")
        recibir_respuestas()
    end
  end
end

NodoCliente.main()
