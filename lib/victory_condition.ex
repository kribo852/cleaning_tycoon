defmodule CleaningTycoon.VictoryCondition do

	def update(game_state) do
		put_in(game_state, [:goals, :consecutive_days],
			if (length(game_state.employees) >= game_state.goals.at_least_employees and game_state.money >= game_state.goals.at_least_money) do
				game_state.goals.consecutive_days + 1
			else
				0
			end
		)
		|> update_in([:goals], fn goals -> 
			if goals.required_consecutive_days <= goals.consecutive_days do
				%{goals | is_victorious: true}
			else
				goals
			end
		end
		)
	end

end
