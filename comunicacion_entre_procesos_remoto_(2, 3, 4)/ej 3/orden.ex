defmodule Orden do
  defstruct id: nil, item: "", prep_ms: 0

  def crear(id, item, prep_ms) do
    %Orden{id: id, item: item, prep_ms: prep_ms}
  end

  def preparar(%Orden{id: id, item: item, prep_ms: prep_ms}) do
    # Simular tiempo de preparación
    :timer.sleep(prep_ms)
    IO.puts("Orden #{id} - #{item} lista")

    %{
      id: id,
      item: item,
      tiempo_preparacion: prep_ms,
      ticket: "ticket_#{id}"
    }
  end
end
