
defmodule CleaningTycoon.Terminal do
	alias Mix.Shell.IO, as: Shell

	def start do
    	game_loop(Storage.get_initial_frontend_memory()) #get the initial setup from the server
  	end

  	def game_loop(tmp_frontend_memory) do
  		Shell.cmd("clear")
  		Shell.info Storage.welcome() <> "\n\n\n"
  		{choices, new_tmp_frontend_memory} = Storage.get_menu_choices(tmp_frontend_memory)
  		Shell.info Storage.get_state_information(new_tmp_frontend_memory)
  		Shell.info	"What do you want to do?"
  		Shell.info "Type Exit to exit"

  		selected = get_selected_choice_from_input(choices)

  		case selected do
  			:exit -> :exit
  				_ -> game_loop(Map.put(new_tmp_frontend_memory, :selected_action, selected))
  		end
  	end

  	
  	def get_selected_choice_from_input(choices) do
  		selected =  IO.gets((Enum.map(choices, fn x -> x.id <>" "<> x.text end) |> Enum.join(", "))  <> "\n\n") |> String.trim()

  		case selected do
  			"Exit" -> :exit
  			_ -> found = Enum.find(choices, fn x -> x.id == selected end)
  				 cond do
  				 	!found -> Shell.info("this choice cannot be found")
  				 			  get_selected_choice_from_input(choices)
  				 	Map.has_key?(found, :subchoices) -> selected <>"."<> get_selected_choice_from_input(found.subchoices)
  				 	true -> selected
  				 		
  				 end
  		end
  	end

end
