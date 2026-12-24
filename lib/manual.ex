
defmodule CleaningTycoon.Manual do

	def show_manual() do
    [
      %{
        id: "1", 
        text: "Manual
You are in the manual, select 1 to continue the game.
On day one, you can select a goal for your cleaning firm.
If you reach the goal, then you are victorious!
In the menu, you can hire new employees, select cleaning jobs for your employees, and educate employees"
      },
      %{
        id: "2", 
        text: "Studying",
        subchoices: show_studying_manual()
      }, 
      %{
        id: "3", 
        text: "Jobs",
        subchoices: show_job_manual()
      }, 
      %{
        id: "4", 
        text: "Hiring new employees",
        subchoices: show_hiring_manual()
      }, 
    ]
  end

  defp show_studying_manual() do
    [%{id: "1", text: "When a employee is studying, it gains a skill point. Select 1 to continue"}]
  end

  defp show_job_manual() do
    [%{id: "1", text: "Jobs. An employee that is assigned to a job brings in income to the firm. Be careful that the employees are skilled enough, or otherwise they will damage the reputation of the firm. Select 1 to continue"}]
  end

  defp show_hiring_manual() do
    [%{id: "1", text: "You can hire new employees, they will start at your firm immedeately. Select 1 to continue"}]
  end

end
