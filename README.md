<p align="center">
  <img src=".gitresources/images/banner.jpg" alt="Project banner" width="70%" />
</p>

<h1 align="center">NES Celeste</h1>
<img src=".gitresources/images/actualNes.gif" alt="haha" width="40%" />
<p align="center">
  <img src=".gitresources/images/1.gif" alt="haha" width="48%" />
  <img src=".gitresources/images/2.gif" alt="death" width="48%" />
  <img src=".gitresources/images/3.gif" alt="death" width="48%" />
  <img src=".gitresources/images/4.gif" alt="death" width="27%" />
  
</p>

<a name="readme-top"></a>
## About The Project
Implemented mechanics:
* General movement mechanics(dash, jump, wall crawling)
* Pick ups(dash shards)
* 4 unique levels
* Score
* Start screen + end screen, pause menu
* Snow particles, death particles


## Level editor
<p align="center">
  <img src=".gitresources/images/tiles.gif" alt="haha" width="48%" />
  <img src=".gitresources/images/collisions.gif" alt="death" width="48%" />
</p>

Kinda shitty design and not super intuitive but helps to export collisions and nametables into binary so you can include it in your project
* Supports Windows and Linux

Collisions are represented as table 64x30 tiles with each slide being represented with 4 bits so it can be reused in other projects if parsing would be implemented

## Group
* Vejas - level design, scrolling, level transition + level loading, title screen, pause menu
* Arshiya - physics
* Javid - end screen, score handling + rendering, music
* Oleh - collisions, player state handling, player rendering, death particles, snow particles, pickups(strawberry, dash shard), level editor

## Getting Started

Project is written in 6502 assembly by Team 6902 for retro console course

### Prerequisites
* Either actual NES + everdrive or any NES emulator

### How to run the project

To build the project you need to have installed cmake, ca65 assembler installed and it needs to be in your environment variables. 

* For windows run the build.bat script
* For linux run the build.sh script 

Those scripts will produce celeste.nes binary which you run either in Mesen or any other NES emulator or in the NES console.

Or you can go to releases, and download the latest release.

## How to play 

### Controls
* You can move with the D-pad
* Dash is performed B
* Jump is performed with A
* You can pause the game with the select
* Depending on the direction that you press with your D-pad, you dash has different direction(diagonal and regular up-down-right-left)
* Crawling on the wall can happen if you are next to the wall and you press the direction to the wall with D-pad
* Crawling happens with the up direction when you are on the wall
* To properly jump from the wall you need to press opposite direction from and then press jump button

<p align="right">(<a href="#readme-top">back to top</a>)</p>


## Acknowledgments

* https://github.com/iProgramMC/CelesteNES inspiration, music and sprite visuals for the project
* https://masswerk.at/6502/6502_instruction_set.html
* https://cc65.github.io/doc/ca65.html
