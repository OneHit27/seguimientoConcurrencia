defmodule NodoClienteNotifs do
  @nodo_cliente :"cliente@192.168.137.239"
  @nodo_servidor :"servidor@192.168.137.1"
  @nombre_proceso :notifs_service

  @lista [
    %Notif{canal: :email, usuario: "ana", plantilla: "bienvenida"},
    %Notif{canal: :sms, usuario: "juan", plantilla: "alerta"},
    %Notif{canal: :push, usuario: "maria", plantilla: "promo"},
    %Notif{canal: :email, usuario: "sofia", plantilla: "recordatorio"},
    %Notif{canal: :push, usuario: "diego", plantilla: "news"}
  ]

  def main() do
    IO.puts("CLIENTE DE NOTIFICACIONES INICIADO")
    iniciar_nodo(@nodo_cliente)

    case Node.connect(@nodo_servidor) do
      true  -> ejecutar_lote()
      false -> IO.puts("No se pudo conectar al servidor.")
    end
  end

  defp iniciar_nodo(nombre) do
    Node.start(nombre)
    Node.set_cookie(:my_cookie)
  end

  defp ejecutar_lote() do
    enviar_notifs()
    recibir_respuestas()
  end

  defp enviar_notifs() do
    Enum.each(@lista, fn notif ->
      send({@nombre_proceso, @nodo_servidor}, {self(), {:notif, notif}})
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

NodoClienteNotifs.main()
