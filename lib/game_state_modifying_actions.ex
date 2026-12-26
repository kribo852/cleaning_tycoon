
defmodule CleaningTycoon.GameStateModifyingActions do
	alias CleaningTycoon.GameConstants
	alias CleaningTycoon.VictoryCondition

	def run_action(["1"], game_state, []) do ## run day no tasks left in the task map
		delta_money = game_state.employees
		|> Enum.map(&(&1.salary))
		|> Enum.sum()

		victory_updated_game_state = VictoryCondition.update(game_state)

		%{game_state: %{victory_updated_game_state | day_counter: game_state.day_counter + 1, 
		random_value: CleaningTycoon.Random.get_random_value_per_day(),
		money: game_state.money - delta_money
		}, tasks: []}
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

		%{game_state: %{game_state | employees: game_state.employees ++ [new_employee]}, tasks: tasks}
	end

	def run_action(["5" | _], game_state, tasks) do ## this is the show manual task, nothing has to be done here
		%{game_state: game_state, tasks: tasks}
	end

	def run_action(["6"], game_state, _) do ## clear current tasks
		%{game_state: game_state, tasks: []}
	end

	def run_action(["7", "1", money_goal], game_state, tasks) do ## set money goal
		%{game_state: put_in(game_state, [:goals, :at_least_money], 
			GameConstants.get_money_goals()
			|> Enum.find(fn({_amount, index}) -> String.to_integer(money_goal) == index end)
			|> elem(0)
			), tasks: tasks}
	end

	def run_action(["7",  "2", employee_goal], game_state, tasks) do ## set employee goal
		%{game_state: put_in(game_state, [:goals, :at_least_employees], 
			GameConstants.get_employee_goals()
			|> Enum.find(fn({_amount, index}) -> String.to_integer(employee_goal) == index end)
			|> elem(0)
			), tasks: tasks}
	end

	def run_action([task_number, employee_number | _] = action, game_state, tasks) when task_number in ["2", "3"] do ## add a task to task map, job or study
		if Enum.find(tasks, fn task -> Enum.at(task, 1) == employee_number end) do
			%{game_state: game_state, tasks: tasks}
		else
			%{game_state: game_state, tasks: [action | tasks]}
		end
	end

	defp run_day_action(["2", employee_number, skill_option_number], _game_state) do ## learn a skill
		skill_atom = GameConstants.get_skills_with_index()
		|> Enum.find(fn({_skill, index}) -> String.to_integer(skill_option_number) == index end)
		|> elem(0)

		fn game_state_to_modify -> 
			index = String.to_integer(employee_number) - 1

  			updated_employees = List.update_at(game_state_to_modify.employees, index, 
  				fn employee ->
    				new_skills = Map.update(employee.skills, skill_atom, 1, &(&1 + 1))
    				%{employee | skills: new_skills}
  				end
  			)
  			%{game_state_to_modify | employees: updated_employees}
		end
	end

	defp run_day_action(["3", employee_number,  job_number], game_state) do #clean a job
		job = GameConstants.get_standard_filtered_jobs(game_state) 
		|> Enum.find(fn({_job, index}) -> String.to_integer(job_number) == index end)
		|> elem(0)

		employee = Enum.at(game_state.employees, String.to_integer(employee_number)-1)
 
		{payment, customer_satisfaction} = get_cleaning_income(employee, job)
        
        fn game_state_to_modify -> %{game_state_to_modify | 
        	money: game_state_to_modify.money + payment, 
        	reputation: game_state_to_modify.reputation + customer_satisfaction } 
    	end
	end

	defp get_cleaning_income(employee, job) do

    	person_skills = GameConstants.get_skills() 
    	|> Enum.map(fn(skill_name) -> employee.skills[skill_name] end)
    	|> Enum.map(fn(skill_value) -> if !skill_value, do: 0, else: skill_value end)

    	wanted_skills = GameConstants.get_skills() 
    	|> Enum.map(fn(skill_name) -> job.needs[skill_name] end)
    	|> Enum.map(fn(skill_value) -> if !skill_value, do: :irrelevant, else: skill_value end)

    	customer_satisfaction = get_roi_value_of_skills(person_skills, wanted_skills)
    	
    	{ job.payment, customer_satisfaction }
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
