
defmodule CleaningTycoon.Application do
  use Application

  @impl true
  def start(_type, _args) do

    initial_game_state = %{
        money: 100,
        reputation: 5,
        employees: [%Employee{}],
        day_counter: 1,
        random_value: CleaningTycoon.Random.get_random_value_per_day(),
        goals: %{
          is_victorious: false, 
          at_least_money: 150, 
          at_least_employees: 5, 
          required_consecutive_days: 10,
          consecutive_days: 0
        }
      }

    Supervisor.start_link([{Storage, initial_game_state}], [strategy: :one_for_one, name: CleaningTycoon.Supervisor])
  end

end
