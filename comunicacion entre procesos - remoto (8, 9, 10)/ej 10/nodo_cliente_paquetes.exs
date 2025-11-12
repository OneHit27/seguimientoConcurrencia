defmodule NodoClientePaquetes do
  @nodo_cliente :"cliente@192.168.137.239"
  @nodo_servidor :"servidor@192.168.137.1"
  @nombre_proceso :paquetes_service

  @lotes [
    %Paquete{id: 1, peso: 2.3, fragil: false},
    %Paquete{id: 2, peso: 1.1, fragil: true},
    %Paquete{id: 3, peso: 4.0, fragil: false},
    %Paquete{id: 4, peso: 0.5, fragil: true},
    %Paquete{id: 5, peso: 3.2, fragil: false}
  ]

  def main() do
    IO.puts("CLIENTE DE LOGÍSTICA INICIADO")
    iniciar_nodo(@nodo_cliente)

    case Node.connect(@nodo_servidor) do
      true  -> ejecutar_lote()
      false -> IO.puts("ERROR: No se pudo conectar al servidor.")
    end
  end

  defp iniciar_nodo(nombre) do
    Node.start(nombre)
    Node.set_cookie(:my_cookie)
  end

  defp ejecutar_lote() do
    enviar_paquetes()
    recibir_respuestas()
  end

  defp enviar_paquetes() do
    Enum.each(@lotes, fn paquete ->
      send({@nombre_proceso, @nodo_servidor}, {self(), {:paquete, paquete}})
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

NodoClientePaquetes.main()
