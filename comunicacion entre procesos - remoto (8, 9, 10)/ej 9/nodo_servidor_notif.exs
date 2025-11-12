defmodule NodoServidorNotifs do
  @nodo_servidor :"servidor@192.168.137.1"
  @nombre_proceso :notifs_service

  def main() do
    IO.puts("SERVIDOR DE NOTIFICACIONES INICIADO")
    iniciar_nodo(@nodo_servidor)
    registrar_servicio(@nombre_proceso)
    loop()
  end

  defp iniciar_nodo(nombre) do
    Node.start(nombre)
    Node.set_cookie(:my_cookie)
  end

  defp registrar_servicio(nombre), do:
    Process.register(self(), nombre)

  defp loop() do
    receive do
      {pid, {:notif, notif}} ->
        resultado = Notif.enviar(notif)
        send(pid, resultado)
        loop()

      {pid, :fin} ->
        send(pid, :fin)

      {pid, otro} ->
        send(pid, {:error, "Mensaje desconocido: #{inspect(otro)}"})
        loop()
    end
  end
end

NodoServidorNotifs.main()
