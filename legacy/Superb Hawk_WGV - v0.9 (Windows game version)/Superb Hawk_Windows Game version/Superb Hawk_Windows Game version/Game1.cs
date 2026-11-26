using System;
using System.Collections.Generic;
using System.Linq;
using Microsoft.Xna.Framework;
using Microsoft.Xna.Framework.Audio;
using Microsoft.Xna.Framework.Content;
using Microsoft.Xna.Framework.GamerServices;
using Microsoft.Xna.Framework.Graphics;
using Microsoft.Xna.Framework.Input;
using Microsoft.Xna.Framework.Media;
///
/// CSCI 313 - Section 1
/// Developed by The C Team  
/// -----MEMBERS------------ 
//   Skibinski Jr., Deovandski
/// ------------------------ 
/// Class: Game1.cs
/// Functionality: Main Game Component
/// Additional Details: --
///
/// Whenever possible use smaller types instead of Int or Int16:
// sbyte ==    -128 to 127
//  byte ==       0 to 255
// short == -32,768 to 32,767
// When converting use (type) before a value from another type. Example:
// upcomingBackground = (sbyte)Game1.rnd.Next(0, 2);
///

// Background and Sprite Information
#region classesSummary
/// --- Background Summary---
///   0 == Forest Background
///   1 == Desert Background
///   2 == City Background
/// -------------------------
/// 
/// --- Obstacle Summary---
///   0 == Yellow Bigger Bird
///   1 == Red Bigger Bird
///   2 == Reserved for Another Bigger Bird
///   3 == Reserved for Another Bigger Bird
///   4 == Telephone Pole
///   5 == WindMill
///   6 == Building
///   7 == Helicopter
///   8 == Reserved for Obstacles
///   9 == Reserved for Obstacles
///   10 == Reserved for Obstacles
///   11 == Reserved for Obstacles
///   12 == Reserved for Obstacles
///   13 == Reserved for Obstacles
///   14 == Reserved for Obstacles
///   15 == Reserved for Obstacles
///   16 == Reserved for Obstacles
///   17 == Reserved for Obstacles
///   18 == Reserved for Obstacles
///   19 == Dark Blue Bird (Food)
///   20 == Green Bird (Food)
///   21 == Light Blue Bird (Food)
///   22 == Reserved for Obstacle (Food)
/// ------------------------
#endregion 

namespace Superb_Hawk
{   
    public class Game1 : Microsoft.Xna.Framework.Game
    {
        //Core Managers
        GraphicsDeviceManager graphics;
        SpriteBatch spriteBatch;
        SpriteManager spriteManager;
        BackgroundManager backgroundManager;
        HUDManager displayManager_HUD;
        MouseState mouseState;

        // Variable to handle the random factor in the game
        public static Random rnd { get; private set; }

        // Current Background Notifier -- See BackgroundManager.Update()
        public static List<sbyte> backgroundUsed_0_List = new List<sbyte>();
        public static List<sbyte> backgroundUsed_800_List = new List<sbyte>();

        // Collision Notifier (Messaging from SpriteManager to HUDManager) -- See SpriteManager.Update()
        public static Boolean collision = false;
        public static short typeOfObstacleCollision = 0;
        public static Boolean obstacleOutOfBounds = false;
        public static short typeOfObstacleOutOfBounds = 0;
        public static short waitTimebetweenCollision = 0;
        public static short waitTimebetweenGameStateChange = 100;

        // Collision Notifier (Messaging from HUDManager to Game1.cs) -- See SpriteManager.Update()
        public static Boolean endGame = false;

        // DEBUG
        static public short nextEnemySpawn;


        // Game State Variable
        gameState currentGameState = gameState.MainMenu;
        enum gameState
        {
            MainMenu,
            challenges,
            Tutorial,
            Credits,
            Playing,
            GameOver,
        }

        // Sound
        Song playingSound;
        bool mainMenuSongStart = true;
        bool inGameSong = false;
        private bool muteSound = false;

        // Buttons
        cButton btnPlay;
        cButton btnCredits;
        cButton btnChallenges;
        cButton btnTutorial;
        cButton btnTutorial_Back;
        cButton soundControl_Mute_ON;
        cButton soundControl_Mute_OFF;
        cButton btnPlay_EndGame;
        cButton btnMenu_EndGame;
        Int16 buttonDelay = 200;
        Int16 buttonDelay_Counter = 0;
        bool canButtonAnswerInput = true;
   
        // Game Window Properties
        static public int gameWidth = 0; 
        static public int gameHeight = 0;

        // Fonts
        SpriteFont gameOverFont;

        // Game1 Constructor
        public Game1()
        {
            rnd = new Random();
            graphics = new GraphicsDeviceManager(this);
            Content.RootDirectory = "Content";
            // Frame rate is 30 fps by default for Windows Phone.
            TargetElapsedTime = TimeSpan.FromTicks(333333);
            // Extend battery life under lock.
            InactiveSleepTime = TimeSpan.FromSeconds(1);
            // background
            TargetElapsedTime = new TimeSpan(0, 0, 0, 0, 60);
            // Set window properties
            gameWidth = Window.ClientBounds.Width;
            gameHeight = Window.ClientBounds.Height;
            // Show mouse on Game
            IsMouseVisible = true;
        }

        // Allows the game to perform initialization
        protected override void Initialize()
        {
            spriteManager = new SpriteManager(this);
            backgroundManager = new BackgroundManager(this);
            displayManager_HUD = new HUDManager(this);
            Components.Add(spriteManager);
            Components.Add(backgroundManager);
            Components.Add(displayManager_HUD);
            base.Initialize();
        }

        // LoadContent will be called once per game and is the place to load all of your content.
        protected override void LoadContent()
        {

            // Create a new SpriteBatch, which can be used to draw textures.
            spriteBatch = new SpriteBatch(GraphicsDevice);
            MediaPlayer.IsRepeating = true;

            // Buttons Texture Path
            btnPlay = new cButton(Content.Load<Texture2D>("Menu Images/PlayButton"), graphics.GraphicsDevice, 4, 4);
            btnPlay_EndGame = new cButton(Content.Load<Texture2D>("Menu Images/PlayButton"), graphics.GraphicsDevice, 4, 4);
            btnMenu_EndGame = new cButton(Content.Load<Texture2D>("Menu Images/PlayButton"), graphics.GraphicsDevice, 4, 4);
            btnChallenges = new cButton(Content.Load<Texture2D>("Menu Images/ChallengesButton"), graphics.GraphicsDevice, 4, 4);
            btnCredits = new cButton(Content.Load<Texture2D>("Menu Images/CreditButton"), graphics.GraphicsDevice, 4, 4);
            btnTutorial = new cButton(Content.Load<Texture2D>("Menu Images/TutorialButton"), graphics.GraphicsDevice, 4, 4);
            btnTutorial_Back = new cButton(Content.Load<Texture2D>("Menu Images/TutorialButton"), graphics.GraphicsDevice, 4, 4);
            soundControl_Mute_ON = new cButton(Content.Load<Texture2D>("Menu Images/MuteButton_ON"), graphics.GraphicsDevice, 8, 8);
            soundControl_Mute_OFF = new cButton(Content.Load<Texture2D>("Menu Images/MuteButton_OFF"), graphics.GraphicsDevice, 8, 8);
                
            // Buttons Position
            btnCredits.setPosition(new Vector2(150, 150));
            btnChallenges.setPosition(new Vector2(425, 150));
            btnPlay.setPosition(new Vector2(150,300));
            btnPlay_EndGame.setPosition(new Vector2(((Window.ClientBounds.Width / 2)+60),((Window.ClientBounds.Height / 4))));
            btnTutorial.setPosition(new Vector2(425, 300));

            // Fonts
            gameOverFont = Content.Load<SpriteFont>(@"Fonts/GameOverFont");
        }

        // UnloadContent will be called once per game to unload all of the content.
        protected override void UnloadContent()
        {
            // TODO: Unload any non ContentManager content here
        }

        // Update Method | Handle the different Game States
        protected override void Update(GameTime gameTime)
        {
            switch (currentGameState)
            {
                // Game State Main Menu
                case gameState.MainMenu:
                    // Handles the Game Music
                    if (mainMenuSongStart == true && muteSound == false) { playingSound = Content.Load<Song>(@"Music\theRestIsSilence"); MediaPlayer.Play(playingSound); mainMenuSongStart = false; inGameSong = true; }
                    // Deactivate Sprite Manager + Background Manager
                    if (spriteManager.Enabled == true)
                    {
                        spriteManager.Enabled = false; 
                        spriteManager.Visible = false;
                        backgroundManager.Enabled = false;
                        backgroundManager.Visible = false;
                    }

                    
                    MouseState mouse = Mouse.GetState();

                    // Change Game State to Playing when Play Button is pressed
                    btnPlay.Update(mouse);
                    if (btnPlay.isClicked == true) { currentGameState = gameState.Playing; btnPlay.isClicked = false; }

                    // Challenges Button Handler
                    btnChallenges.Update(mouse);
                    // Add Implementation here

                    // Credits Button Handler
                    btnCredits.Update(mouse);
                    // Add Implementation here

                    // Tutorial Button Handler
                    btnTutorial.Update(mouse);
                    if (btnTutorial.isClicked == true) { currentGameState = gameState.Tutorial; btnTutorial.isClicked = false; }

                    // Mute Button Handler
                    soundControl_Mute_ON.Update(mouse);
                    if (soundControl_Mute_ON.isClicked == true && muteSound == false)
                    {
                        if (canButtonAnswerInput == true)
                        {
                            MediaPlayer.Stop();
                            muteSound = true;
                            canButtonAnswerInput = false;
                        }

                    }

                    // Mute Button Handler
                    soundControl_Mute_OFF.Update(mouse);
                    if (soundControl_Mute_OFF.isClicked && muteSound == true)
                    {
                        if (canButtonAnswerInput == true)
                        {
                            muteSound = false;
                            mainMenuSongStart = true;
                            canButtonAnswerInput = false;
                        }
                    }

                    // Allows the game to exit only on Main Menu
                    if (GamePad.GetState(PlayerIndex.One).Buttons.Back == ButtonState.Pressed)
                        this.Exit();
 
                    // Special Handling instructions for Windows Game
                    KeyboardState keyState = Keyboard.GetState();
                    if (keyState.IsKeyDown(Keys.Escape))
                     {
                         this.Exit();
                     }
                    break; // End Main Menu State

                case gameState.Playing:
                    // Add more code here

                    // Handles the Game Music
                    if (inGameSong == true && muteSound == false){playingSound = Content.Load<Song>(@"Music\bumpandrun");MediaPlayer.Play(playingSound);inGameSong = false;mainMenuSongStart = true;}
                   
                    // Make sprite Manager Active
                    if (spriteManager.Enabled == false)
                    {
                        spriteManager.Enabled = true;
                        spriteManager.Visible = true;
                        backgroundManager.Enabled = true;
                        backgroundManager.Visible = true;
                    }

                    // Update Sprite Manager
                    spriteManager.Update(gameTime, displayManager_HUD.CurrentPixelsTraveled());
                     
                    // Update Background
                    backgroundManager.Update(gameTime, displayManager_HUD.CurrentPixelsTraveled());
                    // Update User Input Counter
                    displayManager_HUD.Update(gameTime);
                    //If endGame is true, go to GameOver.
                    if (endGame == true)
                    {
                        currentGameState = gameState.GameOver;
                        
                    }
                    // Allows the game to exit to the Main Menu
                    if (GamePad.GetState(PlayerIndex.One).Buttons.Back == ButtonState.Pressed)
                    { currentGameState = gameState.MainMenu; }
                    // Special Handling instructions for Windows Game
                    KeyboardState keyState1 = Keyboard.GetState();
                    if (keyState1.IsKeyDown(Keys.Escape))
                    {
                        currentGameState = gameState.MainMenu;
                    }
                    break;

                    // Tutorial Game State
                case gameState.Tutorial:
                    if (spriteManager.Enabled == true)
                    {
                        spriteManager.Enabled = false;
                        spriteManager.Visible = false;
                        backgroundManager.Enabled = false;
                        backgroundManager.Visible = false;
                    }
                    // Allows the game to exit to the Main Menu
                    if (GamePad.GetState(PlayerIndex.One).Buttons.Back == ButtonState.Pressed)
                    { currentGameState = gameState.MainMenu; }
                    // Special Handling instructions for Windows Game
                    KeyboardState keyState2 = Keyboard.GetState();
                    if (keyState2.IsKeyDown(Keys.Escape))
                    {
                        currentGameState = gameState.MainMenu;
                    }
                    break;

                //Game over screen
                case gameState.GameOver:
                    MouseState mouse_EndGame = Mouse.GetState();
                    if (displayManager_HUD.staminaLevel == 0) { displayManager_HUD.staminaLevel = displayManager_HUD.staminaLimit;}
                    // Change Game State to Playing when Play Button is pressed
                    btnPlay_EndGame.Update(mouse_EndGame);
                    if (btnPlay_EndGame.isClicked) { currentGameState = gameState.Playing; endGame = false; displayManager_HUD.score = 0; btnPlay_EndGame.isClicked = false; }
                    // Allows the game to exit to the Main Menu
                    if (GamePad.GetState(PlayerIndex.One).Buttons.Back == ButtonState.Pressed)
                    { currentGameState = gameState.MainMenu; }
                    // Special Handling instructions for Windows Game
                    KeyboardState keyState3 = Keyboard.GetState();
                    if (keyState3.IsKeyDown(Keys.Escape))
                    {
                        currentGameState = gameState.MainMenu;
                    }
                    break;
            }
            // Make sure that the button is not activated within the same second
            if (canButtonAnswerInput == false)
            {
                buttonDelay_Counter++;
                if (buttonDelay == buttonDelay_Counter) { buttonDelay_Counter = 0; canButtonAnswerInput = true; }
            }
            base.Update(gameTime);
        }

        // Draw Method | Handle the different Game States
        protected override void Draw(GameTime gameTime)
        {
            GraphicsDevice.Clear(Color.Black);
           switch (currentGameState)
            {
                // Game State Main Menu
                case gameState.MainMenu:
                   // Add more code here
                    spriteBatch.Begin(SpriteSortMode.Immediate, BlendState.AlphaBlend);
                    spriteBatch.Draw(Content.Load<Texture2D>("Menu Images/MainMenu -- V2"), new Rectangle(0, 0, 800, 500), Color.White);
                    if (muteSound == false)
                    {
                        soundControl_Mute_OFF.Draw(spriteBatch);
                    }
                    else
                    {
                        soundControl_Mute_ON.Draw(spriteBatch);
                    }
                    btnPlay.Draw(spriteBatch);
                    btnChallenges.Draw(spriteBatch);
                    btnCredits.Draw(spriteBatch);
                    btnTutorial.Draw(spriteBatch);
                    spriteBatch.End();
                    break;

                // Game State Playing
                case gameState.Playing:
                    // Add more code here
                    spriteBatch.Begin(SpriteSortMode.BackToFront, BlendState.AlphaBlend);
                    // Call Sprite Manager to Draw Sprites
                    spriteManager.Draw(gameTime);
                    // Call Background Manager to Draw Backgrounds
                    backgroundManager.Draw(gameTime, spriteBatch);
                    spriteBatch.End();
                    // Draw Debug Information
                    spriteBatch.Begin(SpriteSortMode.Immediate, BlendState.AlphaBlend);
                    // Draw HUD
                    displayManager_HUD.Draw(spriteBatch);
                    spriteBatch.End();
                    break;

                // Game State Tutorial
                case gameState.Tutorial:
                    spriteBatch.Begin(SpriteSortMode.BackToFront, BlendState.AlphaBlend);
                    spriteBatch.Draw(Content.Load<Texture2D>("Menu Images/Tutorial"), new Rectangle(0, 0, 800, 500), Color.White);
                    spriteBatch.End();
                    break;
                case gameState.GameOver:
                    GraphicsDevice.Clear(Color.White);
                    spriteBatch.Begin(SpriteSortMode.BackToFront, BlendState.AlphaBlend);
                    backgroundManager.Draw(gameTime, spriteBatch);
                    spriteManager.Draw(gameTime);
                    spriteBatch.End();
                    spriteBatch.Begin(SpriteSortMode.Immediate, BlendState.AlphaBlend);
                    //Writes "Game Over!" in top center of screen
                    string gameover = "Game Over!";
                    spriteBatch.DrawString(gameOverFont, gameover,
                        new Vector2((Window.ClientBounds.Width / 1)
                        - (gameOverFont.MeasureString(gameover).X / 1),
                        (Window.ClientBounds.Height / 8F)
                        -(gameOverFont.MeasureString(gameover).Y / 8F)),
                        Color.Black);

                    //displays the Score when they lose below the game over message
                    gameover = "Your Score: " + displayManager_HUD.score;
                    spriteBatch.DrawString(gameOverFont, gameover,
                        new Vector2((Window.ClientBounds.Width / 1)
                        -(gameOverFont.MeasureString(gameover).X / 1),
                        (Window.ClientBounds.Height/8F)
                        -(gameOverFont.MeasureString(gameover).Y/8F)+30),
                        Color.Black);

                    //draw the play button
                    btnPlay_EndGame.Draw(spriteBatch);
                    spriteBatch.End();
                    break;
            }
            base.Draw(gameTime);
        }


    } // End Class
} // End Namespace
