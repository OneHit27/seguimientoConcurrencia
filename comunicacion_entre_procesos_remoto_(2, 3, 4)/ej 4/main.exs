defmodule Main do
  alias ReviewsApp

  def main do
    reviews = [
      Review.crear(1, "La atención fue Excelente y el PRODUCTO fue muy BUENO"),
      Review.crear(2, "El envío tardó, pero la calidad es muy buena"),
      Review.crear(3, "ME ENCANTÓ el servicio, 100% recomendado!"),
      Review.crear(4, "La presentación del producto es genial")
    ]

    # Ejecutar benchmark local
    ReviewsApp.correr(reviews)
  end
end

Main.main()
