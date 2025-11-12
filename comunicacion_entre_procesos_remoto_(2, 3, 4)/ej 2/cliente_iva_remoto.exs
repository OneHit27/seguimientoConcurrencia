defmodule ClienteIvaRemoto do
  @nodo_cliente :"cliente@192.168.137.239"
  @nodo_servidor :"servidor@192.168.137.1"
  @nombre_proceso :servicio_iva

  def main() do
    productos = [
      %{nombre: "Laptop", stock: 15, precio_sin_iva: 1200.00, iva: 0.16},
      %{nombre: "Mouse inalámbrico", stock: 50, precio_sin_iva: 25.00, iva: 0.16},
      %{nombre: "Teclado mecánico", stock: 30, precio_sin_iva: 80.00, iva: 0.16},
      %{nombre: "Monitor 27 pulgadas", stock: 20, precio_sin_iva: 300.00, iva: 0.16},
      %{nombre: "Disco SSD 1TB", stock: 40, precio_sin_iva: 90.00, iva: 0.16},
      %{nombre: "Smartphone", stock: 25, precio_sin_iva: 850.00, iva: 0.16},
      %{nombre: "Tablet", stock: 18, precio_sin_iva: 600.00, iva: 0.16},
      %{nombre: "Impresora láser", stock: 12, precio_sin_iva: 150.00, iva: 0.16},
      %{nombre: "Auriculares Bluetooth", stock: 60, precio_sin_iva: 45.00, iva: 0.16},
      %{nombre: "Cámara web HD", stock: 35, precio_sin_iva: 70.00, iva: 0.16}
    ]

    IO.puts("INICIANDO CLIENTE IVA REMOTO")
    iniciar_nodo(@nodo_cliente)
    establecer_conexion(@nodo_servidor)
    |> iniciar_procesamiento(productos)
  end

  defp iniciar_nodo(nombre) do
    Node.start(nombre)
    Node.set_cookie(:cookie)
    IO.puts("Nodo cliente iniciado: #{nombre}")
  end

  defp establecer_conexion(nodo_remoto) do
    case Node.connect(nodo_remoto) do
      true ->
        IO.puts("Conectado al servidor: #{nodo_remoto}")
        true
      false ->
        IO.puts("No se pudo conectar al servidor: #{nodo_remoto}")
        false
    end
  end

  defp iniciar_procesamiento(false, _productos), do: IO.puts("No se puede continuar sin conexión")

  defp iniciar_procesamiento(true, productos) do
    IO.puts("Iniciando procesamiento remoto de #{length(productos)} productos...")

    # Enviar todos los productos
    Enum.each(productos, &enviar_producto/1)

    # Enviar señal de fin
    send({@nombre_proceso, @nodo_servidor}, {self(), :fin})

    # Recibir respuestas
    recibir_respuestas(length(productos))
  end

  defp enviar_producto(producto) do
    send({@nombre_proceso, @nodo_servidor}, {self(), producto})
  end

  defp recibir_respuestas(0), do: :ok

  defp recibir_respuestas(cantidad_esperada) do
    receive do
      :fin ->
        IO.puts("Procesamiento completado")
        :ok

      {:error, mensaje} ->
        IO.puts("Error: #{mensaje}")
        recibir_respuestas(cantidad_esperada - 1)

      precio_final when is_float(precio_final) ->
        IO.puts("Precio final calculado: $#{:erlang.float_to_binary(precio_final, decimals: 2)}")
        recibir_respuestas(cantidad_esperada - 1)

      respuesta_desconocida ->
        IO.puts("Respuesta desconocida: #{inspect(respuesta_desconocida)}")
        recibir_respuestas(cantidad_esperada - 1)

    after
      5000 ->
        IO.puts("Timeout esperando respuestas")
        :timeout
    end
  end
end

ClienteIvaRemoto.main()
