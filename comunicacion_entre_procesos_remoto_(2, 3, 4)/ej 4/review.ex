defmodule Review do
  defstruct id: nil, texto: ""

  def crear(id, texto) do
    %Review{id: id, texto: texto}
  end
end
