defmodule Producto do
  defstruct nombre: "", stock: 0, precio_sin_iva: 0.0, iva: 0.0

  def precio_final(%Producto{} = producto) do
    producto.precio_sin_iva * (1 + producto.iva)
  end

  def crear_producto(nombre, stock, precio_sin_iva, iva) do
    %Producto{nombre: nombre, stock: stock, precio_sin_iva: precio_sin_iva, iva: iva}
  end
end
