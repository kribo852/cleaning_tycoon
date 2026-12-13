
defmodule CleaningTycoon.GameConstants do

#this is called at startup, that is why it is public
  defp get_all_cleaning_jobs() do
    [
     %{name: "Stairwells in an appartment complex", needs: %{vacuuming: 2, mopping: 7}, payment: 12, min_rep_needed: 2},

     %{name: "Street sweeping", needs: %{sweeping: 3}, payment: 8, min_rep_needed: 1},

     %{name: "Hotel", needs: %{vacuuming: 5, window_cleaning: 3, bed_making: 5}, payment: 35, min_rep_needed: 6},

     %{name: "School classrooms and corridors", needs: %{vacuuming: 2, mopping: 4, porcelain_cleaning: 2}, payment: 16, min_rep_needed: 4},

     %{name: "Bar toilets", needs: %{mopping: 3, porcelain_cleaning: 3},  payment: 10, min_rep_needed: 1},

     %{name: "Move out cleaning", needs: %{vacuuming: 1, mopping: 3, porcelain_cleaning: 3, window_cleaning: 3},  payment: 15, min_rep_needed: 3},

     %{name: "Passed away estate cleaning", needs: %{vacuuming: 1, mopping: 1, porcelain_cleaning: 1, window_cleaning: 1},  payment: 10, min_rep_needed: 2}
   ]
  end


  def get_skills() do
    [:vacuuming, :mopping, :sweeping, :window_cleaning, :bed_making, :porcelain_cleaning]
  end

  def get_skills_with_index() do
    get_skills()
    |> Enum.with_index(1)
  end

  def get_standard_filtered_jobs(%{random_value: rv, reputation: rep}) do
    get_all_cleaning_jobs()
    |> Enum.with_index(1)
    |> Enum.filter(fn({job, index}) -> job.min_rep_needed <= rep and (rem(rv + index, 3) > 0) end)
    |> Enum.map(fn({job, _index}) -> job end)
    |> Enum.with_index(1)
  end

  def get_available_employees_for_hire(%{random_value: rv, reputation: rep}) do
    rv_surname = rv * 11

    first_names = ["Mia", "Victor", "Steven", "Tilda", "Clara", "René", "Wilma", "Duncan", "Gary"]
    surnames = ["Mop", "Vacuum" , "Sweep", "Tidy", "Clean", "Rinse", "Wash", "Duster", "Gardener"]

    no_of_skills = round(length(get_skills()) * Enum.random(25..100) / 100)
    selected_skills = Enum.take_random(get_skills(), no_of_skills)

    skill_map_with_value = Map.new(selected_skills, fn key -> {key, Enum.random(1..5)} end)

    Enum.map(1..5, fn(index) -> Enum.at(first_names, rem((rv + index * 11), length(first_names))) <> " " <> Enum.at(surnames, rem((rv_surname + index * 11 + 11), length(surnames))) end)
    |> Enum.map(fn(name) -> %Employee{name: name , can_fire: true, skills: skill_map_with_value} end)
    |> Enum.with_index(1)
  end

  def get_money_goals() do
    0..9
    |> Enum.with_index(1)
    |> Enum.map(fn {number, index} -> {round(:math.pow(2, number/3)*150), index} end)
  end

  def get_employee_goals() do
    0..9
    |> Enum.with_index(1)
    |> Enum.map(fn {number, index} -> {round(:math.pow(2, number/3)*5), index} end)
  end

end