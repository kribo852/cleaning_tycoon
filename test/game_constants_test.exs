defmodule GameConstantsTest do
  use ExUnit.Case

  test "count the number of elements in jobs" do
    assert length(CleaningTycoon.GameConstants.get_standard_filtered_jobs(
      %{random_value: 3, reputation: 10})) == 5
  end

  test "count the number of elements in jobs with lower rep" do
    assert length(CleaningTycoon.GameConstants.get_standard_filtered_jobs(
      %{random_value: 3, reputation: 2})) == 4
  end

  test "call the get employees method and get potential employees as a reply" do
    result =  CleaningTycoon.GameConstants.get_available_employees_for_hire(
      %{random_value: 1234, reputation: 2})

    assert elem(Enum.at(result, 0), 0).name == "Tilda Wash"
    assert elem(Enum.at(result, 1), 0).name == "René Gardener"
  end

end
