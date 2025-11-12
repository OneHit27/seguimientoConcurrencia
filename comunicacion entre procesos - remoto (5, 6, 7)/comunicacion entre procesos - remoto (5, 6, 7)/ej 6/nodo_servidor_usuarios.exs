
defmodule NodoServidorUsuarios do
  @nodo_servidor :"servidor-usuarios@localhost"
  @nombre_proceso :user_validator_service

  def main() do
    IO.puts("SERVIDOR DE VALIDACION DE USUARIOS INICIADO")
    iniciar_nodo(@nodo_servidor)
    registrar_servicio(@nombre_proceso)
    procesar_mensajes()
  end

  defp iniciar_nodo(nombre) do
    Node.start(nombre)
    Node.set_cookie(:my_cookie)
  end

  defp registrar_servicio(nombre_servicio_local), do:
    Process.register(self(), nombre_servicio_local)

  defp procesar_mensajes() do
    receive do
      {productor, {:tarea, usuario}} ->
        require User
        require UserValidator
        resultado = UserValidator.validar(usuario)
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

NodoServidorUsuarios.main()
