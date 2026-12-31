
defmodule CleaningTycoon.GameSaver do
  @moduledoc """
  Sparar spelresultat till en JSON-fil.

  Varje sparning läggs till som ett nytt objekt i en lista, så att
  gamla resultat aldrig skrivs över.
  """

  @default_path "results.json"

  @doc """
  Sparar ett resultat. Tar en map med:

    * `:days` - antalet dagar det tog att vinna
    * `:victorycondition` - en map som beskriver vinstvillkoret

  ## Exempel

      GameSaver.save(%{
        days: 42,
        victorycondition: %{type: "conquest", player: "Anna"}
      })
  """
  @spec save(map(), String.t()) :: :ok | {:error, term()}
  def save(result, path \\ @default_path) when is_map(result) do
    with {:ok, old_results} <- read_results(path),
         new_entry <- build_entry(result),
         updated <- old_results ++ [new_entry],
         json <- Jason.encode!(updated, pretty: true),
         :ok <- File.write(path, json <> "\n") do
      :ok
    end
  end

  @doc """
  Läser alla sparade resultat. Returnerar en lista av maps,
  eller `[]` om filen inte finns.
  """
  @spec load(String.t()) :: {:ok, [map()]} | {:error, term()}
  def load(path \\ @default_path) do
    read_results(path)
  end

  defp build_entry(result) do
    %{
      "days" => Map.get(result, :days) || Map.get(result, "days"),
      "victorycondition" =>
        Map.get(result, :victorycondition) || Map.get(result, "victorycondition"),
      "saved_at" => DateTime.utc_now() |> DateTime.to_iso8601()
    }
  end

  defp read_results(path) do
    case File.read(path) do
      {:ok, content} when content in ["", nil] ->
        {:ok, []}

      {:ok, content} ->
        case Jason.decode(content) do
          {:ok, results} when is_list(results) -> {:ok, results}
          {:ok, other} -> {:error, {:unexpected_format, other}}
          {:error, reason} -> {:error, reason}
        end

      {:error, :enoent} ->
        {:ok, []}

      {:error, reason} ->
        {:error, reason}
    end
  end
end