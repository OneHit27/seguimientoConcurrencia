defmodule ClienteIvaLocal do
  @nodo_cliente :cliente_iva
  @nodo_servidor :servidor_iva
  @servicio_remoto {:calculador_iva, @nodo_servidor}
  @nombre_servicio_local :receptor_resultados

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

    IO.puts("INICIANDO CLIENTE IVA LOCAL")
    iniciar_nodo(@nodo_cliente)
    registrar_servicio_local()
    establecer_conexion(@nodo_servidor)
    |> iniciar_procesamiento(productos)
  end

  defp iniciar_nodo(nombre) do
    Node.start(nombre)
    #Node.set_cookie(:iva_local_cookie)
    IO.puts("Nodo cliente local iniciado: #{nombre}")
  end

  defp registrar_servicio_local() do
    Process.register(self(), @nombre_servicio_local)
    IO.puts("Servicio local registrado: #{@nombre_servicio_local}")
  end

  defp establecer_conexion(nodo_remoto) do
    case Node.connect(nodo_remoto) do
      true ->
        IO.puts("Conectado al servidor local: #{nodo_remoto}")
        true
      false ->
        IO.puts("No se pudo conectar al servidor local: #{nodo_remoto}")
        false
    end
  end

  defp iniciar_procesamiento(false, _productos), do: IO.puts("No se puede continuar sin conexión")

  defp iniciar_procesamiento(true, productos) do
    IO.puts("Iniciando procesamiento local de #{length(productos)} productos...")

    # Enviar todos los productos al servidor
    Enum.each(productos, &enviar_producto/1)

    # Enviar señal de fin
    send(@servicio_remoto, {self(), :fin})

    # Recibir y mostrar resultados
    recibir_resultados(length(productos), [])
  end

  defp enviar_producto(producto) do
    send(@servicio_remoto, {self(), producto})
  end

  defp recibir_resultados(0, resultados) do
    IO.puts("RESUMEN DE RESULTADOS:")
    Enum.each(resultados, fn {nombre, precio} ->
      IO.puts("   #{nombre}: $#{:erlang.float_to_binary(precio, decimals: 2)}")
    end)
    IO.puts("Procesamiento local completado")
    :ok
  end

  defp recibir_resultados(cantidad_esperada, resultados) do
    receive do
      :fin ->
        IO.puts("Señal de fin recibida")
        recibir_resultados(cantidad_esperada, resultados)

      {:error, mensaje} ->
        IO.puts("Error: #{mensaje}")
        recibir_resultados(cantidad_esperada - 1, resultados)

      {nombre, precio_final} ->
        IO.puts("#{nombre}: $#{:erlang.float_to_binary(precio_final, decimals: 2)}")
        recibir_resultados(cantidad_esperada - 1, [{nombre, precio_final} | resultados])

      respuesta_desconocida ->
        IO.puts("Respuesta desconocida: #{inspect(respuesta_desconocida)}")
        recibir_resultados(cantidad_esperada - 1, resultados)

    after
      3000 ->
        IO.puts("Timeout esperando respuestas restantes: #{cantidad_esperada}")
        :timeout
    end
  end
end

ClienteIvaLocal.main()
