defmodule VictoryConditionTest do
  use ExUnit.Case

  test "get an updated gamestate when there is enough money and employees for victory" do
    new_game_state = CleaningTycoon.VictoryCondition.update(%{
      employees: [],
      money: 150,
      goals: %{
          is_victorious: false, 
          at_least_money: 150, 
          at_least_employees: 0, 
          required_consecutive_days: 10,
          consecutive_days: 0
          }
        }
    )

    assert new_game_state.goals.consecutive_days == 1
  end

  test "set victorious" do
    new_game_state = CleaningTycoon.VictoryCondition.update(%{
      employees: [],
      money: 150,
      goals: %{
          is_victorious: false, 
          at_least_money: 150, 
          at_least_employees: 0, 
          required_consecutive_days: 10,
          consecutive_days: 9
          }
        }
    )

    assert new_game_state.goals.is_victorious
  end

  test "shall not set victorious on too few employees" do
    new_game_state = CleaningTycoon.VictoryCondition.update(%{
      employees: [],
      money: 150,
      goals: %{
          is_victorious: false, 
          at_least_money: 150, 
          at_least_employees: 1, 
          required_consecutive_days: 10,
          consecutive_days: 9
          }
        }
    )

    assert not new_game_state.goals.is_victorious
  end

  test "shall not update the date counter when there is too little money" do
    new_game_state = CleaningTycoon.VictoryCondition.update(%{
      employees: [],
      money: 145,
      goals: %{
          is_victorious: false, 
          at_least_money: 150, 
          at_least_employees: 0, 
          required_consecutive_days: 10,
          consecutive_days: 0
          }
        }
    )

    assert new_game_state.goals.consecutive_days == 0
  end

end
