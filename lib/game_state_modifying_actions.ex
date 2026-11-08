
defmodule CleaningTycoon.GameStateModifyingActions do
	alias CleaningTycoon.GameConstants

	def run_action(["1"], game_state, []) do ## run day no tasks left in the task map
		%{game_state: %{game_state | day_counter: game_state.day_counter + 1, 
		random_value: CleaningTycoon.Random.get_random_value_per_day()}, tasks: []}
	end

	def run_action(["1"], game_state, [first_task | rest_tasks]) do ## run day
		game_state_changing_action = run_day_action(first_task, game_state) 

		return_val = run_action(["1"], game_state, rest_tasks) 

		%{return_val | game_state: game_state_changing_action.(return_val.game_state)}
	end

	#hire an employee immediately, without waiting for the next day
	def run_action(["4", employee_number], game_state, tasks) do
		new_employee = GameConstants.get_available_employees_for_hire(game_state)
		|> Enum.find(fn({_employee, index}) -> String.to_integer(employee_number) == index end)
		|> elem(0)

		%{game_state: %{game_state | staff: game_state.staff ++ [new_employee]}, tasks: tasks}
	end

	def run_action([_ | _] = action, game_state, tasks) do ## add a task to task map
		%{game_state: game_state, tasks: [action | tasks]}
	end

	defp run_day_action(["2", employee_number, skill_option_number], game_state) do ## learn a skill
		skill_atom = GameConstants.get_skills_with_index()
		|> Enum.find(fn({_skill, index}) -> String.to_integer(skill_option_number) == index end)
		|> elem(0)


		fn game_state_to_modify -> 
			learning_employee = Enum.at(game_state_to_modify.staff, String.to_integer(employee_number) - 1)
			learning_employee_skills = learning_employee.skills

			updated_skills = Map.put(learning_employee_skills, skill_atom, 1 + Map.get(learning_employee_skills, skill_atom, 0))

			updated_staff_list = game_state_to_modify.staff
			|> Enum.map(fn(e) -> if e.name == learning_employee.name, do: %{e | skills: updated_skills}, else: e end)
			%{game_state_to_modify | staff: updated_staff_list} 
		end
	end

	defp run_day_action(["3", employee_number,  prospect_number], game_state) do #clean a prospect
		prospect = GameConstants.get_standard_filtered_prospects(game_state) 
		|> Enum.find(fn({_prospect, index}) -> String.to_integer(prospect_number) == index end)
		|> elem(0)

		employee = Enum.at(game_state.staff, String.to_integer(employee_number)-1)
 
		{payment, customer_satisfaction} = get_cleaning_income(employee, prospect)
        
        fn game_state_to_modify -> %{game_state_to_modify | 
        	money: game_state_to_modify.money + payment, 
        	reputation: game_state_to_modify.reputation + customer_satisfaction } 
    	end
	end

	defp get_cleaning_income(employee, prospect) do

    	person_skills = GameConstants.get_skills() 
    	|> Enum.map(fn(skill_name) -> employee.skills[skill_name] end)
    	|> Enum.map(fn(skill_value) -> if !skill_value, do: 0, else: skill_value end)

    	wanted_skills = GameConstants.get_skills() 
    	|> Enum.map(fn(skill_name) -> prospect.needs[skill_name] end)
    	|> Enum.map(fn(skill_value) -> if !skill_value, do: :irrelevant, else: skill_value end)

    	customer_satisfaction = get_roi_value_of_skills(person_skills, wanted_skills)
    	
    	{ prospect.payment, customer_satisfaction }
  	end


	defp get_roi_value_of_skills(actual_skills, needed_skills) do
		sum = Enum.zip(actual_skills, needed_skills) 
		|> Enum.reduce(0, fn {actual, needed}, acc -> acc + 
			if needed == :irrelevant do
				0
			else
				case actual - needed do
	      			x when x < 0 -> x
	      			x when x >= 2 -> 1
	      			_ -> 0
	  			end
			end
		end
		)

		sum
	end

end
