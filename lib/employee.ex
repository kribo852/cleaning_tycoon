defmodule Employee do
	defstruct name: "Molly Manager", skills: %{vacuuming: 3, mopping: 3}, can_fire: false, speed: 5, mood: 5, stress: 5, salary: 5
end

defimpl String.Chars, for: Employee do
  def to_string(employee) do

    "#{employee.name}\n  #{employee.skills |> Enum.map(fn {key, value} -> "#{key}: #{value}" end) |> Enum.join(" ")}"
  end
end
