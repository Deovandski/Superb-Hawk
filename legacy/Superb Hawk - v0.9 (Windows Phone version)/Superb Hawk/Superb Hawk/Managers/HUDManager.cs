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
using System.Text;
///
/// CSCI 313 - Section 1
/// Developed by The C Team  
/// -----MEMBERS------------ 
//   Skibinski Jr., Deovandski
/// ------------------------ 
/// Class: UserInputCounter.cs
/// Functionality: Controls the HUD and the data behind it. It previosly was UserInputCounter.cs
/// Additional Details: 
/// 
/// StaminaLimit Cannot be changed after Game1 is instanciated otherwise a null Exception will happen.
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
    public class HUDManager : Microsoft.Xna.Framework.GameComponent
    {
        // Variables
        private int PixelsCounter; public int CurrentPixelsTraveled() { return PixelsCounter; }
        public byte staminaLimit = 5;
        public byte staminaLevel = 0;
        private Boolean collisionTrue = false;
        public int score = 0;

        // Fonts
        SpriteFont debugFont;
        SpriteFont scoreFont;

        // Stamina Bar Variables
        private Stamina stamina_Depleted;
        private Stamina stamina_2_1;
        private Stamina stamina_2_2; 
        private Stamina stamina_3_1;
        private Stamina stamina_3_2;
        private Stamina stamina_3_3;
        private Stamina stamina_4_1;
        private Stamina stamina_4_2;
        private Stamina stamina_4_3;
        private Stamina stamina_4_4;
        private Stamina stamina_5_1;
        private Stamina stamina_5_2;
        private Stamina stamina_5_3;
        private Stamina stamina_5_4;
        private Stamina stamina_5_5;
        private List<Stamina> stamineList = new List<Stamina>();

        // Contructor
        public HUDManager(Game game)
            : base(game)
        {
           
        }

        // Initialization method
        public override void Initialize()
        {
            LoadContent();
            base.Initialize();
        }
        protected void LoadContent()
        {     
            // Load Font
            scoreFont = Game.Content.Load<SpriteFont>(@"fonts/ScoreFont");
            debugFont = Game.Content.Load<SpriteFont>("Fonts/Arial");

            #region StaminaLoader
            // Load Common Stamina Bar (Used when Stamina Level reaches 0)
            stamina_Depleted = new Stamina(Game.Content.Load<Texture2D>("HUD/Stamina Bar/Stamina_Depleted"), new Rectangle(320, 10, 134, 23));
            stamineList.Add(stamina_Depleted);

            // Load and Setup Stamina Bar system to 2 levels
            if (staminaLimit == 2)
            {
                stamina_2_1 = new Stamina(Game.Content.Load<Texture2D>("HUD/Stamina Bar/2/Stamina_2_1"), new Rectangle(320, 10, 134, 23));
                stamina_2_2 = new Stamina(Game.Content.Load<Texture2D>("HUD/Stamina Bar/2/Stamina_2_2"), new Rectangle(320, 10, 134, 23));
                stamineList.Add(stamina_2_1); 
                stamineList.Add(stamina_2_2);
                staminaLevel = 2;
            }

            // Load and Setup Stamina Bar system to 3 levels
            if (staminaLimit == 3)
            {
                stamina_3_1 = new Stamina(Game.Content.Load<Texture2D>("HUD/Stamina Bar/3/Stamina_3_1"), new Rectangle(320, 10, 134, 23));
                stamina_3_2 = new Stamina(Game.Content.Load<Texture2D>("HUD/Stamina Bar/3/Stamina_3_2"), new Rectangle(320, 10, 134, 23));
                stamina_3_3 = new Stamina(Game.Content.Load<Texture2D>("HUD/Stamina Bar/3/Stamina_3_3"), new Rectangle(320, 10, 134, 23));
                stamineList.Add(stamina_3_1);
                stamineList.Add(stamina_3_2);
                stamineList.Add(stamina_3_3);
                staminaLevel = 3;
            }

            // Load and Setup Stamina Bar system to 4 levels
            if (staminaLimit == 4)
            {
                stamina_4_1 = new Stamina(Game.Content.Load<Texture2D>("HUD/Stamina Bar/4/Stamina_4_1"), new Rectangle(320, 10, 134, 23));
                stamina_4_2 = new Stamina(Game.Content.Load<Texture2D>("HUD/Stamina Bar/4/Stamina_4_2"), new Rectangle(320, 10, 134, 23));
                stamina_4_3 = new Stamina(Game.Content.Load<Texture2D>("HUD/Stamina Bar/4/Stamina_4_3"), new Rectangle(320, 10, 134, 23));
                stamina_4_4 = new Stamina(Game.Content.Load<Texture2D>("HUD/Stamina Bar/4/Stamina_4_4"), new Rectangle(320, 10, 134, 23));
                stamineList.Add(stamina_4_1);
                stamineList.Add(stamina_4_2);
                stamineList.Add(stamina_4_3);
                stamineList.Add(stamina_4_4);
                staminaLevel = 4;
            }

            // Load and Setup Stamina Bar system to 5 levels -- Current Max
            if (staminaLimit == 5)
            {
                stamina_5_1 = new Stamina(Game.Content.Load<Texture2D>("HUD/Stamina Bar/5/Stamina_5_1"), new Rectangle(320, 10, 134, 23));
                stamina_5_2 = new Stamina(Game.Content.Load<Texture2D>("HUD/Stamina Bar/5/Stamina_5_2"), new Rectangle(320, 10, 134, 23));
                stamina_5_3 = new Stamina(Game.Content.Load<Texture2D>("HUD/Stamina Bar/5/Stamina_5_3"), new Rectangle(320, 10, 134, 23));
                stamina_5_4 = new Stamina(Game.Content.Load<Texture2D>("HUD/Stamina Bar/5/Stamina_5_4"), new Rectangle(320, 10, 134, 23));
                stamina_5_5 = new Stamina(Game.Content.Load<Texture2D>("HUD/Stamina Bar/5/Stamina_5_5"), new Rectangle(320, 10, 134, 23));
                stamineList.Add(stamina_5_1);
                stamineList.Add(stamina_5_2);
                stamineList.Add(stamina_5_3);
                stamineList.Add(stamina_5_4);
                stamineList.Add(stamina_5_5);
                staminaLevel = 5;
            }
#endregion

        }

        // Allows the game component to update itself.
        public override void Update(GameTime gameTime)
        {
            // Updates Pixels Traveled
            PixelsCounter = PixelsCounter + 1;

            // Provides functionality so that the same enemie is not detected twice
            if (Game1.waitTimebetweenCollision > 0)
            {
                Game1.waitTimebetweenCollision--;
            }

            #region UpdateMethod
            // Collision Detection Agent -- Listens to Game1.cs for Collision -- See SpriteManager.Update()
            if (Game1.collision == true)
            {
                switch (Game1.typeOfObstacleCollision)
                {
                    //   0 == Yellow Bigger Bird
                    case 0:
                        collisionTrue = true;
                        score -= 20;
                        break;
                    //   1 == Red Bigger Bird
                    case 1:
                        collisionTrue = true;
                        score -= 20;
                        break;
                    //   2 == Reserved for Another Bigger Bird
                    case 2:
                        collisionTrue = true;
                        score -= 20;
                        break;
                    //   3 == Reserved for Another Bigger Bird
                    case 3:
                        collisionTrue = true;
                        score -= 20;
                        break;
                    //   4 == Telephone Pole
                    case 4:
                        collisionTrue = true;
                        score -= 20;
                        break;
                    //   5 == WindMill
                    case 5:
                        collisionTrue = true;
                        score -= 20;
                        break;
                    //   6 == Building
                    case 6:
                        collisionTrue = true;
                        score -= 20;
                        break;
                    //   7 == Helicopter
                    case 7:
                        collisionTrue = true;
                        score -= 20;
                        break;
                    //   8 == Reserved for Obstacles
                    case 8:
                        collisionTrue = true;
                        score -= 20;
                        break;
                    //   9 == Reserved for Obstacles
                    case 9:
                        collisionTrue = true;
                        score -= 20;
                        break;
                    //   10 == Reserved for Obstacles
                    case 10:
                        collisionTrue = true;
                        score -= 20;
                        break;
                    //   11 == Reserved for Obstacles
                    case 11:
                        collisionTrue = true;
                        score -= 20;
                        break;
                    //   12 == Reserved for Obstacles
                    case 12:
                        collisionTrue = true;
                        score -= 20;
                        break;
                    //   13 == Reserved for Obstacles
                    case 13:
                        collisionTrue = true;
                        score -= 20;
                        break;
                    //   14 == Reserved for Obstacles
                    case 14:
                        collisionTrue = true;
                        score -= 20;
                        break;
                    //   15 == Reserved for Obstacles
                    case 15:
                        collisionTrue = true;
                        score -= 20;
                        break;
                    //   16 == Reserved for Obstacles
                    case 16:
                        collisionTrue = true;
                        score -= 20;
                        break;
                    //   17 == Reserved for Obstacles
                    case 17:
                        collisionTrue = true;
                        score -= 20;
                        break;
                    //   18 == Reserved for Obstacles
                    case 18:
                        collisionTrue = true;
                        score -= 20;
                        break;
                    //   19 == Dark Blue Bird (Food)
                    case 19:
                        score += 20;
                        break;
                    //   20 == Green Bird (Food)
                    case 20:
                        score += 15;
                        break;
                    //   21 == Light Blue Bird (Food)
                    case 21:
                        score += 20;
                        break;
                    //   22 == Reserved for Obstacle (Food)
                    case 22:
                        score += 20;
                        break;
                }
                Game1.collision = false;
                Game1.typeOfObstacleCollision = -1;
            } // End Collision Detection Agent

                // Verifies if a collision indeed Happened
                if (collisionTrue == true) { staminaLevel--; collisionTrue = false; }
                if (collisionTrue == true) { collisionTrue = false; }

                // Out Of Bounds Collision Detection Agent -- Listens to Game1.cs for Collision -- See SpriteManager.Update()
            if (Game1.obstacleOutOfBounds == true)
            {
                switch (Game1.typeOfObstacleOutOfBounds)
                {
                    //   0 == Yellow Bigger Bird
                    case 0:
                        score += 10;
                        break;
                    //   1 == Red Bigger Bird
                    case 1:
                        score += 10;
                        break;
                    //   2 == Reserved for Another Bigger Bird
                    case 2:
                        score += 10;
                        break;
                    //   3 == Reserved for Another Bigger Bird
                    case 3:
                        score += 10;
                        break;
                    //   4 == Telephone Pole
                    case 4:
                        score += 10;
                        break;
                    //   5 == WindMill
                    case 5:
                        score += 10;
                        break;
                    //   6 == Building
                    case 6:
                        score += 10;
                        break;
                    //   7 == Helicopter
                    case 7:
                        score += 10;
                        break;
                    //   8 == Reserved for Obstacles
                    case 8:
                        score += 10;
                        break;
                    //   9 == Reserved for Obstacles
                    case 9:
                        score += 10;
                        break;
                    //   10 == Reserved for Obstacles
                    case 10:
                        score += 10;
                        break;
                    //   11 == Reserved for Obstacles
                    case 11:
                        score += 10;
                        break;
                    //   12 == Reserved for Obstacles
                    case 12:
                        score += 10;
                        break;
                    //   13 == Reserved for Obstacles
                    case 13:
                        score += 10;
                        break;
                    //   14 == Reserved for Obstacles
                    case 14:
                        score += 10;
                        break;
                    //   15 == Reserved for Obstacles
                    case 15:
                        score += 10;
                        break;
                    //   16 == Reserved for Obstacles
                    case 16:
                        score += 10;
                        break;
                    //   17 == Reserved for Obstacles
                    case 17:
                        score += 10;
                        break;
                    //   18 == Reserved for Obstacles
                    case 18:
                        score += 10;
                        break;
                    //   19 == Dark Blue Bird (Food)
                    case 19:
                        score -= 20;
                        break;
                    //   20 == Green Bird (Food)
                    case 20:
                        score -= 20;
                        break;
                    //   21 == Light Blue Bird (Food)
                    case 21:
                        score -= 20;
                        break;
                    //   22 == Reserved for Obstacle (Food)
                    case 22:
                        score -= 20;
                        break;
                }

                Game1.obstacleOutOfBounds = false;
                Game1.typeOfObstacleOutOfBounds = -1;
            }// End Out Of Bounds Collision Detection Agent
#endregion

            base.Update(gameTime);
        }

        // Draw Method
        public void Draw(SpriteBatch spriteBatch)
        {
            #region staminaDrawer
            // Update Stamina Bar based on Current Stamina Limit and Stamina Level
            if (staminaLimit == 2)
            {
                switch (staminaLevel)
                {
                    case 1:
                        stamina_2_1.Draw(spriteBatch);
                        break;
                    case 2:
                        stamina_2_2.Draw(spriteBatch);
                        break;
                }
            }
            if (staminaLimit == 3)
            {
                switch (staminaLevel)
                {
                    case 1:
                        stamina_3_1.Draw(spriteBatch);
                        break;
                    case 2:
                        stamina_3_2.Draw(spriteBatch);
                        break;
                    case 3:
                        stamina_3_3.Draw(spriteBatch);
                        break;
                }
            }
            if (staminaLimit == 4)
            {
                switch (staminaLevel)
                {
                    case 1:
                        stamina_4_1.Draw(spriteBatch);
                        break;
                    case 2:
                        stamina_4_2.Draw(spriteBatch);
                        break;
                    case 3:
                        stamina_4_3.Draw(spriteBatch);
                        break;
                    case 4:
                        stamina_4_4.Draw(spriteBatch);
                        break;
                }
            }
            if (staminaLimit == 5)
            {
                switch (staminaLevel)
                {
                    case 1:
                        stamina_5_1.Draw(spriteBatch);
                        break;
                    case 2:
                        stamina_5_2.Draw(spriteBatch);
                        break;
                    case 3:
                        stamina_5_3.Draw(spriteBatch);
                        break;
                    case 4:
                        stamina_5_4.Draw(spriteBatch);
                        break;
                    case 5:
                        stamina_5_5.Draw(spriteBatch);
                        break;
                }
            }
            #endregion
            // Draw the common Staminar Bar if Stamina level is 0 | Notifies Game1.cs to endGame
            if (staminaLevel == 0) { stamina_Depleted.Draw(spriteBatch); Game1.endGame = true; }

            //Display Player's Score

            // Draw Text
            spriteBatch.DrawString(scoreFont, "Score: " + score,
    new Vector2(10, 10), Color.Black, 0, Vector2.Zero,
    1, SpriteEffects.None, 1);

            /// Use for General DEBUG

            String bcg_O_list = " ";
            String bcg_800_list = " ";

            // Prepare List to be printed:
#if DEBUG
            StringBuilder builder = new StringBuilder();
            builder.Append(" | ");
            foreach (sbyte element in Game1.backgroundUsed_0_List) // Loop through all strings
            {
                builder.Append(element).Append(" | "); // Append string to StringBuilder
            }
            bcg_O_list = builder.ToString(); // Get string from StringBuilder
            builder = null; // REMOVES String Builder
            StringBuilder builder2 = new StringBuilder();
            builder2.Append(" | ");
            foreach (sbyte element in Game1.backgroundUsed_800_List) // Loop through all strings
            {
                builder2.Append(element).Append(" | "); // Append string to StringBuilder
            }
            bcg_800_list = builder2.ToString(); // Get string from StringBuilder
            builder2 = null; // REMOVES String Builder
#else
            bcg_0_list = "DEBUG MODE ONLY... ";
            bcg_800_list = "DEBUG MODE ONLY... ";
#endif
            spriteBatch.DrawString(debugFont, "Next Enemy Spawn: " + Game1.nextEnemySpawn, new Vector2(20, 40), Color.Black);
            spriteBatch.DrawString(debugFont, "BackgroundList_0: " + bcg_O_list, new Vector2(20, 60), Color.Black);
            spriteBatch.DrawString(debugFont, "BackgroundList_1: " + bcg_800_list, new Vector2(20, 80), Color.Black);
            

        }
    }
}
