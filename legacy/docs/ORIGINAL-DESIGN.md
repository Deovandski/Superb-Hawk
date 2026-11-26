# The 2014 design, summarised

A plain summary of *Final Game Design & Concept Document, Superb Hawk*, version 3.0 (9 May 2014), and of the change log from the final report. The documents themselves aren't kept here because they list the team members by name; quotes are marked. v2 of the game is built from this list.

## Concept

- **Genre:** infinite runner ("endless running game"). Landscape, Hawk on the left, everything comes in from the right.
- **Story:** "Hawk is a young bird. He needs to fly from the nest and eat food or he will starve." The player guides him past everything that would harm him.
- **Control:** one input only. Touch (or hold) and Hawk climbs; let go and he glides down. "The hawk will not lose any stamina upon contact with the ground."
- **Stamina:** lost when Hawk hits anything that isn't food, and when he doesn't eat fast enough. Eating small birds refills it. At zero, it's game over.
- **Score:** always going up in the top-left corner, with more for eating and surviving. Game over shows the score and a button to play again.
- **Difficulty:** grows over time, "including the game speed", and should react to how well the player is doing.
- **Style and theme:** cartoon style, nature themes (food chain, habitats), a relaxed feel for short breaks.
- **Platform plan:** XNA, Windows Phone 7.0+, free with ads in the menu and at game over (the ads were never made, and v2 has none).

## Menus

Start (later "Tap to Fly"), Tutorial, Challenges, Credits, Music on/off, and a Hawk Market "where the player buys power-ups" with food as the currency (like Jetpack Joyride). Sharing a score on social networks would earn extra food.

## Scenarios

A continuous scrolling background switching between Forest, Desert ("Country") and City, "symbolizing the hawk making a journey". Harder scenarios (the city) bring more obstacles.

## Antagonists

All of them cost stamina, by different amounts; all move in straight lines except bosses.

- Bigger birds (red and yellow)
- Telephone pole, building, fence (on the ground)
- Remote control helicopters, small drones (flying)
- Wind mill (spinning blades)
- Wind current (pushes Hawk off course for a while)
- Bird hunters in green shirts (their shots cost stamina)
- Pro hunters in red shirts (their shots kill at once)
- Kids with slingshots (less damage than hunters)
- Power grid (electrified wires: instant death)
- RC helicopter boss: moves up and down as it crosses; if Hawk survives long enough it leaves.

Death animations were drawn for hitting an obstacle and for electrocution.

## Player rewards

Small birds to eat (stamina), and power-ups used as soon as they're picked up:

- **Helmet:** one hit without losing stamina.
- **Rocket:** fly faster.
- **Invincibility:** 5 to 10 seconds of hits that cost nothing.
- **Slow Time:** 5 seconds.
- **Increase Stamina.**
- **Strike Team:** mini hawks collect all the food.
- **Hunt Mode:** 10 seconds where food restores more stamina.

Challenges that add to the score: fly X distance in one game; eat X birds; fly 30 seconds without eating; die at X distance; fly into every obstacle once; collect every type of food once.

## Sound

Background music on a loop (menu: a calm song; forest: relaxing; country and city: upbeat), a bigger-bird call when one appears, a thud on a hit, a munch when eating, a start-up tone for a new game, engine noise for drones and helicopters, electricity near the power grid, chirps for the mini hawks, a slingshot sound, wind, and a rocket.

## Change log (from the final report)

- **v0.1 to v0.3:** first prototypes (including "Superb Owl" with a scrolling background).
- **v0.4:** first alpha, built from the prototypes.
- **v0.5:** all resources organised; the user input counter; in-game debug text; first backgrounds and the background manager.
- **v0.6:** new menu with pictures and buttons; random enemies; score counter; collision effect sprites; new backgrounds.
- **v0.7:** sprites resized; several backgrounds; obstacle type numbers; smaller number types to save memory; `UserInputCounter` became `HUDManager`; stamina bar; collision detection; new scoring; game over started.
- **v0.8:** game over state; sprites fixed; obstacles spawn by scenario; background fixes and better scenario picking; background debug lists.
- **v0.9:** game over screen finished; Back button in every state; sound button; background fixes; difficulty factor; obstacles in more scenarios; wind current started (not in game); all three food birds.
