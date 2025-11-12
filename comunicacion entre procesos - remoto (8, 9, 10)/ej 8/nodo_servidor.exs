defmodule NodoServidor do
  @nodo_servidor :"servidor@192.168.137.1"
  @nombre_proceso :backoffice_service

  def main() do
    IO.puts("SERVIDOR BACKOFFICE INICIADO")
    iniciar_nodo(@nodo_servidor)
    registrar_servicio(@nombre_proceso)
    procesar_mensajes()
  end

  def iniciar_nodo(nombre) do
    Node.start(nombre)
    Node.set_cookie(:my_cookie)
  end

  defp registrar_servicio(nombre_servicio_local), do:
    Process.register(self(), nombre_servicio_local)

  defp procesar_mensajes() do
    receive do
      {productor, {:tarea, tarea}} ->
        resultado = Tareas.ejecutar(tarea)
        send(productor, resultado)
        procesar_mensajes()

      {productor, :fin} ->
        send(productor, :fin)

      {productor, otro} ->
        send(productor, {:error, "Mensaje desconocido: #{inspect(otro)}"})
        procesar_mensajes()
    end
  end
end

NodoServidor.main()
