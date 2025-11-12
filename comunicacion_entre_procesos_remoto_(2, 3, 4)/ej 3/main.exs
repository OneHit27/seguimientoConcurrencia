defmodule Main do
  alias CafeteriaApp

  def main do
    ordenes = [
      Orden.crear(1, "Café", 1000),
      Orden.crear(2, "Té", 1500),
      Orden.crear(3, "Capuchino", 2000),
      Orden.crear(4, "Chocolate", 1200),
      Orden.crear(5, "Expreso", 800)
    ]

    # Ejecutar benchmark local
    CafeteriaApp.correr(ordenes)
  end
end

Main.main()
