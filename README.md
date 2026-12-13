# CleaningTycoon

## Description
A textbased tycoon game where you run a cleaning firm. You employ people, select different types of cleaning missions.


## Run the application

### Requirements
It is required that Elixir is installed in order to run the game

mix run -e 'CleaningTycoon.Terminal.start()'

This starts the genserver and then the terminal application on the same virtual machine.

## Manual
There is a manual once you open the game, you access it via the menu system of the game. The goal is to make it complete.

## TO DO, suggestion of features to implement

* A victory goal (reputation, ~~money~~, number of employees)
* ~~A pre menu, before the game, where the player can enter the game goals/objectives~~
* ~~Employees~~
* ~~View information about employees~~
* ~~Hire employees~~
* Gardening prospects
* Different levels of studying
* Self studies (where several employees teach each other)
* Mood, depending on if the employee think there is enough time on a shift, and salary.
* ~~Filter prospects by reputation needed~~
* ~~Day counter, this controls the pseudorandom function that spawns new employees and prospects~~
* Equipment
* Loans
* ~~A manual~~
* Buy new offices, for more employees, and increased reputation
* ~~Unit tests for the victory update function, that shall be broken out to a module of its own~~
* Save highscore to file
* Show highscore on the first day on the same level
* Tidy up the naming prospects -> jobs, staff -> employees
* Mood, speed, and thievery
* Salary bumping
* Firing employees


