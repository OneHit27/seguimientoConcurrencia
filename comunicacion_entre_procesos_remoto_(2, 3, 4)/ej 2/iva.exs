defmodule Main do

  def main() do
    productos = [
      Producto.crear_producto("Laptop", 15, 1200.00, 0.16),
      Producto.crear_producto("Mouse inalámbrico", 50, 25.00, 0.16),
      Producto.crear_producto("Teclado mecánico", 30, 80.00, 0.16),
      Producto.crear_producto("Monitor 27 pulgadas", 20, 300.00, 0.16),
      Producto.crear_producto("Disco SSD 1TB", 40, 90.00, 0.16),
      Producto.crear_producto("Smartphone", 25, 850.00, 0.16),
      Producto.crear_producto("Tablet", 18, 600.00, 0.16),
      Producto.crear_producto("Impresora láser", 12, 150.00, 0.16),
      Producto.crear_producto("Auriculares Bluetooth", 60, 45.00, 0.16),
      Producto.crear_producto("Cámara web HD", 35, 70.00, 0.16)
    ]
    proceso_secuencial(productos)
    proceso_concurrente(productos)
  end

  #SECUENCIAL
  defp proceso_secuencial(productos) do
    lista_final = Enum.map(productos, fn producto -> {producto.nombre , Producto.precio_final(producto)} end)
    IO.inspect(lista_final)
  end

  #CONCURRENTE
  defp proceso_concurrente(productos) do
    tareas = Enum.map(productos, fn producto -> Task.async(fn -> {producto.nombre, Producto.precio_final(producto)} end) end)
    lista_final = Task.await_many(tareas, 10)
    IO.inspect(lista_final)
  end
end

Main.main()
