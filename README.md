# Love2D Game Project Made in Lua (Moon) in Portuguese.

## Overview
This is a basic Love2D project template to help you get started with building a game. The project structure is organized to separate different components of the game, making it easier to manage and develop.

## Project Structure
```
love2d-game Repo
│
├── main.lua                 # Main entry point of the Love2D application
├── conf.lua                 # Configuration settings for the Love2D application
├── extra.lua                # Contains experimental and unused configuration settings / functions
├── Playstore assets         # Contails all assets for publishing the game to playstore
│
├── assets                   # Directory for game assets
│    ├── sounds              # Directory for sound files
│    ├── fonts               # Directory for font files
│    └── graphics            # Directory for graphics files
│ 
├── Builds                   # Contains pre complied apk and abb file ready to play / publish on playstore
│    ├── Pixel runner.apk    # Last complied apk
│    └── Pixel runner.abb    # Last complied abb
│ 
└── README.md                # Project documentation
```

## Getting Started

### Prerequisites
- Ensure you have Love2D installed on your machine. You can download it from [the Love2D website](https://love2d.org/).

### Running the Game
1. Clone or download the project repository.
2. Navigate to the project directory in your terminal.
3. Run the game using Love2D by executing the following command:
   ```
   love .
   ```

### Project Files
- **src/main.lua**: This file contains the main functions for loading, updating, and drawing the game (All game logic will be found under these 3 functions).
- **src/conf.lua**: This file is used to set up the game window and other configurations.
- **src/assets/sounds**: Place your sound files here.
- **src/assets/fonts**: Place your font files here.

## Contributing
Feel free to contribute to this project by adding new features, fixing bugs, or improving documentation. 

## License
This project is open-source and available under the MIT License.