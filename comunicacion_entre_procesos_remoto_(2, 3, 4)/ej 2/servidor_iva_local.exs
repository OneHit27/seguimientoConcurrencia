defmodule ServidorIvaLocal do
  @nodo_servidor :servidor_iva
  @nombre_proceso :calculador_iva

  def main() do
    IO.puts("INICIANDO SERVIDOR IVA LOCAL")
    iniciar_nodo(@nodo_servidor)
    registrar_servicio(@nombre_proceso)
    procesar_solicitudes()
  end

  defp iniciar_nodo(nombre) do
    Node.start(nombre)
    #Node.set_cookie(:iva_local_cookie)
    IO.puts("Nodo servidor local iniciado: #{nombre}")
  end

  defp registrar_servicio(nombre_servicio) do
    Process.register(self(), nombre_servicio)
    IO.puts("Servicio local registrado: #{nombre_servicio}")
  end

  defp procesar_solicitudes() do
    receive do
      {cliente_pid, :fin} ->
        send(cliente_pid, :fin)
        IO.puts("Servidor local terminando...")

      {cliente_pid, producto} ->
        respuesta = calcular_precio_final(producto)
        send(cliente_pid, respuesta)
        procesar_solicitudes()

      mensaje_desconocido ->
        IO.puts("Mensaje desconocido recibido: #{inspect(mensaje_desconocido)}")
        procesar_solicitudes()
    end
  end

  defp calcular_precio_final(%{nombre: nombre, precio_sin_iva: precio, iva: iva}) do
    precio_final = precio * (1 + iva)
    {nombre, precio_final}
  end

  defp calcular_precio_final(producto_invalido) do
    {:error, "Producto inválido: #{inspect(producto_invalido)}"}
  end
end

ServidorIvaLocal.main()
