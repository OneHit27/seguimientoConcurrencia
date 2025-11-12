defmodule ServidorIva do
  @nodo_servidor :"servidor@192.168.137.1"
  @nombre_proceso :servicio_iva

  def main() do
    IO.puts("INICIANDO SERVIDOR IVA")
    iniciar_nodo(@nodo_servidor)
    registrar_servicio(@nombre_proceso)
    procesar_solicitudes()
  end

  defp iniciar_nodo(nombre) do
    Node.start(nombre)
    Node.set_cookie(:cookie)
    IO.puts("Nodo servidor iniciado: #{nombre}")
  end

  defp registrar_servicio(nombre_servicio) do
    Process.register(self(), nombre_servicio)
    IO.puts("Servicio registrado: #{nombre_servicio}")
  end

  defp procesar_solicitudes() do
    receive do
      {cliente, :fin} ->
        send(cliente, :fin)
        IO.puts("Servidor terminando...")

      {cliente, producto} ->
        respuesta = calcular_precio_final(producto)
        send(cliente, respuesta)
        procesar_solicitudes()

      mensaje_desconocido ->
        IO.puts("Mensaje desconocido recibido: #{inspect(mensaje_desconocido)}")
        procesar_solicitudes()
    end
  end

  defp calcular_precio_final(%{precio_sin_iva: precio, iva: iva}) do
    precio * (1 + iva)
  end

  defp calcular_precio_final(producto_invalido) do
    {:error, "Producto inválido: #{inspect(producto_invalido)}"}
  end
end

ServidorIva.main()
