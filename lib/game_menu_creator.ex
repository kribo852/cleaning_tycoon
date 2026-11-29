
defmodule CleaningTycoon.GameMenuCreator do
  alias CleaningTycoon.GameConstants
  alias CleaningTycoon.GameStateModifyingActions


  ##in the case of an empty tmp memory
  def run_game_actions(state, nil) do
     {  
      state,
      get_game_choices(state),
      %{task_mapping: [], selected_action: ""}
     }
  end

  #return {choices, new_tmp_frontend_memory}, 
  def run_game_actions(game_state, %{task_mapping: task_mapping, selected_action: selected_action}) do

    splited_action_list = String.split(selected_action, ".")

    %{game_state: new_game_state, tasks: new_task_map} = 
    GameStateModifyingActions.run_action(splited_action_list, game_state, task_mapping)

    {
      new_game_state,
      get_game_choices(new_game_state),
      %{task_mapping: new_task_map, selected_action: ""}
    }
  end

  defp get_game_choices(%{day_counter: 1} = game_state) do
    get_standard_game_choices(game_state) ++ [
      %{id: "6", text: "Set goal", subchoices: 
        [
          %{id: "1", text: "Set money goal. Your goal for this game is to have at least #{game_state.goals.at_least_money} CleanCoinz for #{game_state.goals.required_consecutive_days} consecutive days", subchoices: get_money_goal_choices() },
          %{id: "2", text: "Set employee goal. Your goal for this game is to have at least #{game_state.goals.at_least_employees} employees for #{game_state.goals.required_consecutive_days} consecutive days", subchoices: get_employee_goal_choices() }
        ]
      }
    ]
  end

  defp get_game_choices(game_state) do
    get_standard_game_choices(game_state)
  end

  defp get_standard_game_choices(game_state) do
    [ 
      %{ id: "1", text: "Start day" }, 
      chain_choice_options( %{ id: "2", text: "Study a capability"}, [ get_employee_task_options(game_state), get_study_skills_as_options() ]),
      chain_choice_options( %{ id: "3", text: "Select a prospect"}, [ get_employee_task_options(game_state), get_cleaning_prospects_as_options(game_state) ]),
      %{ id: "4", text: "Hire more employees", subchoices: get_potential_hire_employees(game_state)},
      %{ id: "5", text: "Show the manual", subchoices: show_manual() }
    ]
  end

  defp get_cleaning_prospects_as_options(game_state) do
    GameConstants.get_standard_filtered_prospects(game_state)
    |> Enum.map(fn({prospect, index}) -> %{ id: "#{index}", text: prospect.name } end)
  end

  defp get_study_skills_as_options() do
    GameConstants.get_skills_with_index()
    |> Enum.map(fn({skill, index}) -> %{ id: "#{index}", text: Atom.to_string(skill) } end)
  end

  defp get_potential_hire_employees(game_state) do
    GameConstants.get_available_employees_for_hire(game_state)
    |> Enum.map(fn({employee, index}) -> %{ id: "#{index}", text: employee.name } end)
  end

  defp get_employee_task_options(%{staff: employees}) do
    employees
    |> Enum.with_index(1)
    |> Enum.map(fn({employee, index}) -> %{ id: "#{index}", text: employee.name } end)
  end

  #visible for testing
  def chain_choice_options(first_level_choice, lower_level_choices) do
    Map.put(first_level_choice, :subchoices, chain_choice_options(lower_level_choices))
  end

  #visible for testing
  def chain_choice_options([last_level_choice]) do
    last_level_choice
  end

  #visible for testing
  def chain_choice_options([first_level_choices | lower_level_choices]) do
    first_level_choices |> 
    Enum.map(fn(choice) -> Map.put(choice, :subchoices, chain_choice_options(lower_level_choices)) end)
  end

  defp show_manual() do
    [
      %{
        id: "1", 
        text: "Manual
You are in the manual, select 1 to continue the game.
On day one, you can select a goal for your cleaning firm.
If you reach the goal, then you are victorious!
In the menu, you can hire new employees, select cleaning jobs for your employees, and educate employees."
      },
      %{
        id: "2", 
        text: "Studying.",
        subchoices: show_studying_manual()
      }, 
      %{
        id: "3", 
        text: "Jobs",
        subchoices: show_job_manual()
      }, 
      %{
        id: "4", 
        text: "Hiring new employees.",
        subchoices: show_hiring_manual()
      }, 
    ]
  end

  defp show_studying_manual() do
    [%{id: "1", text: "When a employee is studying, it gains a skill point. Select 1 to continue"}]
  end

  defp show_job_manual() do
    [%{id: "1", text: "Jobs. An employee that is assigned to a job brings in income to the firm. Be carful that the employee is skilled enough, or otherwise it will damage the reputation of the firm. Select 1 to continue"}]
  end

  defp show_hiring_manual() do
    [%{id: "1", text: "You can hire new employees. Select 1 to continue"}]
  end

  defp get_money_goal_choices do
    GameConstants.get_money_goals()
     |> Enum.map(fn({goal, index}) -> %{ id: "#{index}", text: "#{goal}" } end)
  end

  defp get_employee_goal_choices do
    GameConstants.get_employee_goals()
     |> Enum.map(fn({goal, index}) -> %{ id: "#{index}", text: "#{goal}" } end)
  end

end
