
defmodule NodoClienteUsuarios do
  @nodo_cliente :"cliente-usuarios@localhost"
  @nodo_servidor :"servidor-usuarios@localhost"
  @nombre_proceso :user_validator_service

  def main() do
    IO.puts("CLIENTE DE VALIDACION DE USUARIOS INICIADO")
    iniciar_nodo(@nodo_cliente)

    case Node.connect(@nodo_servidor) do
      true ->
        usuarios = [
          %User{email: "juan@example.com", edad: 25, nombre: "Juan Perez"},
          %User{email: "maria123@example.com", edad: 19, nombre: "Maria"},
          %User{email: "invalid-email.com", edad: 30, nombre: "Carlos"},
          %User{email: "ana@example.com", edad: -5, nombre: "Ana"},
          %User{email: "pedro@example.com", edad: 45, nombre: ""},
          %User{email: "lola@", edad: 22, nombre: "Lola Ruiz"},
          %User{email: "sofia@example.org", edad: 0, nombre: "  Sofia  "},
          %User{email: "roberto@example.net", edad: 80, nombre: "Roberto"},
          %User{email: "   @example.com", edad: 18, nombre: "Luis"},
          %User{email: "vale@example.com", edad: 20, nombre: " "},
          %User{email: "david@example.com", edad: 13, nombre: "David"},
          %User{email: "jose@example.com", edad: 150, nombre: "Jose"},
          %User{email: "sin_arrobaexample.com", edad: 25, nombre: "Noelia"},
          %User{email: "nina@mail.com", edad: 29, nombre: "Nina"},
          %User{email: "x@x.x", edad: 40, nombre: "Min"},
        ]
        ejecutar_lote(usuarios)
      false -> IO.puts("No se pudo conectar al servidor.")
    end
  end

  defp iniciar_nodo(nombre) do
    Node.start(nombre)
    Node.set_cookie(:my_cookie)
  end

  defp ejecutar_lote(usuarios) do
    enviar_tareas(usuarios)
    recibir_respuestas()
  end

  defp enviar_tareas(usuarios) do
    Enum.each(usuarios, fn usuario ->
      send({@nombre_proceso, @nodo_servidor}, {self(), {:tarea, usuario}})
    end)

    send({@nombre_proceso, @nodo_servidor}, {self(), :fin})
  end

  defp recibir_respuestas() do
    receive do
      :fin ->
        IO.puts("Lote de validacion de usuarios completado.")
      respuesta ->
        IO.inspect(respuesta, label: "Resultado Validacion")
        recibir_respuestas()
    end
  end
end

Code.require_file("user.ex", __DIR__)
NodoClienteUsuarios.main()
