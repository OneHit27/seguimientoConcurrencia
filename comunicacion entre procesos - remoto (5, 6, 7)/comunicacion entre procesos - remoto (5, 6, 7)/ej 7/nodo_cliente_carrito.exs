
defmodule NodoClienteCarrito do
  @nodo_cliente :"cliente-carrito@localhost"
  @nodo_servidor :"servidor-carrito@localhost"
  @nombre_proceso :carrito_service

  def main() do
    IO.puts("CLIENTE DE PROCESAMIENTO DE CARRITOS INICIADO")
    iniciar_nodo(@nodo_cliente)

    case Node.connect(@nodo_servidor) do
      true ->
        carritos = [
          %Carrito{
            id: 1,
            cupon: "DESC10",
            items: [
              %Item{nombre: "Café", categoria: "bebida", precio: 3000, cantidad: 2},
              %Item{nombre: "Pan", categoria: "comida", precio: 1500, cantidad: 1}
            ]
          },
          %Carrito{
            id: 2,
            cupon: nil,
            items: [
              %Item{nombre: "Jugo", categoria: "bebida", precio: 2500, cantidad: 3},
              %Item{nombre: "Galletas", categoria: "dulce", precio: 1000, cantidad: 2}
            ]
          },
          %Carrito{
            id: 3,
            cupon: "DESC20",
            items: [
              %Item{nombre: "Chocolate", categoria: "dulce", precio: 5000, cantidad: 1},
              %Item{nombre: "Té", categoria: "bebida", precio: 2000, cantidad: 2}
            ]
          }
        ]
        ejecutar_lote(carritos)
      false -> IO.puts("No se pudo conectar al servidor.")
    end
  end

  defp iniciar_nodo(nombre) do
    Node.start(nombre)
    Node.set_cookie(:my_cookie)
  end

  defp ejecutar_lote(carritos) do
    enviar_tareas(carritos)
    recibir_respuestas()
  end

  defp enviar_tareas(carritos) do
    Enum.each(carritos, fn carrito ->
      send({@nombre_proceso, @nodo_servidor}, {self(), {:tarea, carrito}})
    end)

    send({@nombre_proceso, @nodo_servidor}, {self(), :fin})
  end

  defp recibir_respuestas() do
    receive do
      :fin ->
        IO.puts("Lote de carritos procesado.")
      respuesta ->
        IO.inspect(respuesta, label: "Resultado Carrito")
        recibir_respuestas()
    end
  end
end

Code.require_file("item.ex", __DIR__)
Code.require_file("carrito.ex", __DIR__)
NodoClienteCarrito.main()
