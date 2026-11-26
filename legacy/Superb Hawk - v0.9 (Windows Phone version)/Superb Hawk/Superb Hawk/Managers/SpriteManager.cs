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
using Superb_Hawk;
///
/// CSCI 313 - Section 1
/// Developed by The C Team  
/// -----MEMBERS------------ 
//   Skibinski Jr., Deovandski
/// ------------------------ 
/// Class: SpriteManager.cs
/// Functionality: Manages Sprites
/// Additional Details: --
/// #region SpawnControl now fully controls spawn. Follow the guidelines when adding information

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
    //This is a game component that implements IUpdateable.
    //Requires DrawableGameComponent in order to draw sprites
    public class SpriteManager : Microsoft.Xna.Framework.DrawableGameComponent
    {
        //Sprite Variables
        List<AutomatedSprite> spriteList = new List<AutomatedSprite>();
        SpriteBatch spriteBatch;
        UserControlledSprite player;

        //Variables -- Obstacle control Algorithm 
        private int randomChecker;
        private bool spawnComplete = false;

        // Random Controller
        private sbyte[] obstacles_Forest = new sbyte[] { 0, 1,21 };
        private sbyte[] obstacles_Desert = new sbyte[] { 0, 1, 4, 7,20,21 };
        private sbyte[] obstacles_City = new sbyte[] { 5, 6, 7,19,21 };
       // private sbyte[] obstacles_Food = new sbyte[] { 19, 20, 21, 22 };

        //Difficulty factor + variables used to spawn sprites
        private Int16 difficultyScalator = 900;
        private Int16 difficultyCounter = 0;
        public sbyte currentDifficulty = 0;
        private sbyte maxDifficulty = 9;
        private byte[] enemyMinTimeSpawn = new byte[] { 20, 20, 30, 25, 30, 25, 20, 15, 5, 0 };
        private byte[] enemyMaxTimeSpawn = new byte[] { 50, 80, 100, 80, 52, 75, 65, 55, 40, 50 };
        public int nextSpawnTime = 0;
        private bool disableDifficulty = false;

        //Contructor
        public SpriteManager(Game1 game) : base(game) {}

        // Initialization Method
        public override void Initialize()  {base.Initialize();}

        // Control Over Enemies Spawn
        #region SpawnControl
        private void SpawnEnemy()
        {
            int randomEnemySelection = -1;

            // Local Variables
            Vector2 speed = Vector2.Zero;
            Vector2 position = Vector2.Zero;

            if (Game1.backgroundUsed_0_List[1] == 0 || Game1.backgroundUsed_800_List[1] == 0) 
            {
                randomEnemySelection = obstacles_Forest[(sbyte)Game1.rnd.Next(0, obstacles_Forest.Length)];
                spawnComplete = true;
            }
            if (Game1.backgroundUsed_0_List[1] == 1 || Game1.backgroundUsed_800_List[1] == 1)
            {
                randomEnemySelection = obstacles_Desert[(sbyte)Game1.rnd.Next(0, obstacles_Desert.Length)];
                spawnComplete = true;
            } 
            if (Game1.backgroundUsed_0_List[1] == 2 || Game1.backgroundUsed_800_List[1] == 2)
            {
                randomEnemySelection = obstacles_City[(sbyte)Game1.rnd.Next(0,obstacles_City.Length)];
                spawnComplete = true;
            }
            AutomatedSprite randomEnemy;

            // Manual DEBUG
//            randomEnemySelection = -1;
            switch (randomEnemySelection)
            {
                ///   0 == Yellow Bigger Bird
                case 0:
                        randomEnemy = new AutomatedSprite(Game.Content.Load<Texture2D>(@"Obstacles/Yellow Bigger bird -- v3"),
                        Vector2.Zero, new Point(150, 150), 10, new Point(0, 0), new Point(3, 3),
                        Vector2.Zero, 100, new Rectangle(800, 250, 200, 200), 5);
                        position = new Vector2(Game.GraphicsDevice.PresentationParameters.BackBufferWidth, Game1.rnd.Next(50, 300));
                        speed = new Vector2(-5, 0);
                        randomEnemy.spritePosition = position;
                        randomEnemy.spriteSpeed = speed;
                        spriteList.Add(randomEnemy);
                    break;
                ///   1 == Red Bigger Bird
                case 1:
                        randomEnemy = new AutomatedSprite(Game.Content.Load<Texture2D>(@"Obstacles/Red Bigger bird -- v3"),
                        Vector2.Zero, new Point(150, 150), 10, new Point(0, 0), new Point(3, 3),
                        Vector2.Zero, 100, new Rectangle(800, 250, 200, 200), 5);
                        position = new Vector2(Game.GraphicsDevice.PresentationParameters.BackBufferWidth, Game1.rnd.Next(50, 300));
                        speed = new Vector2(-5, 0);
                        randomEnemy.spritePosition = position;
                        randomEnemy.spriteSpeed = speed;
                        spriteList.Add(randomEnemy);
                    spriteList.Add(randomEnemy);
                    break;
                ///   2 == Reserved for Another Bigger Bird
                case 2:
                    /* randomEnemy = new AutomatedSprite(SPECIFICS HERE);
                    position = new Vector2(Game.GraphicsDevice.PresentationParameters.BackBufferWidth, 268);
                    speed = new Vector2(-5, 0);
                    randomEnemy.spritePosition = position;
                    randomEnemy.spriteSpeed = speed;
                    spriteList.Add(randomEnemy);*/
                    break;
                ///   3 == Reserved for Another Bigger Bird
                case 3:
                    /* randomEnemy = new AutomatedSprite(SPECIFICS HERE);
                    position = new Vector2(Game.GraphicsDevice.PresentationParameters.BackBufferWidth, 268);
                    speed = new Vector2(-5, 0);
                    randomEnemy.spritePosition = position;
                    randomEnemy.spriteSpeed = speed;
                    spriteList.Add(randomEnemy);*/
                    break;
                ///   4 == Telephone Pole
                case 4:
                    randomEnemy = new AutomatedSprite(Game.Content.Load<Texture2D>(@"Obstacles/Telephone Pole -- V2"),
                    Vector2.Zero, new Point(130, 150), 10, new Point(0, 0), new Point(2, 1),
                    Vector2.Zero, 1000, new Rectangle(800, 250, 200, 200), 4);
                    position = new Vector2(Game.GraphicsDevice.PresentationParameters.BackBufferWidth, 317);
                    speed = new Vector2(-5, 0);
                    randomEnemy.spritePosition = position;
                    randomEnemy.spriteSpeed = speed;
                    spriteList.Add(randomEnemy);
                     break;
                ///   5 == WindMill
                 case 5:
                    randomEnemy = new AutomatedSprite(Game.Content.Load<Texture2D>(@"Obstacles/Windmill -- V2"),
                    Vector2.Zero, new Point(35, 150), 10, new Point(0, 0), new Point(4, 1),
                    Vector2.Zero, 100, new Rectangle(800, 250, 200, 200), 5);
                    position = new Vector2(Game.GraphicsDevice.PresentationParameters.BackBufferWidth, 317);
                    speed = new Vector2(-5, 0);
                    randomEnemy.spritePosition = position;
                    randomEnemy.spriteSpeed = speed;
                    spriteList.Add(randomEnemy);
                    break;
                ///   6 == Building
                 case 6:
                    randomEnemy = new AutomatedSprite(Game.Content.Load<Texture2D>(@"Obstacles/Building Sprite -- V2"),
                    Vector2.Zero, new Point(125, 250), 10, new Point(0, 0), new Point(2, 1),
                    Vector2.Zero,500, new Rectangle(800, 250, 200, 200), 6);
                    position = new Vector2(Game.GraphicsDevice.PresentationParameters.BackBufferWidth, 215);
                    speed = new Vector2(-5, 0);
                    randomEnemy.spritePosition = position;
                    randomEnemy.spriteSpeed = speed;
                    spriteList.Add(randomEnemy);
                    break;
                ///   7 == Helicopter
                 case 7:
                    randomEnemy = new AutomatedSprite(Game.Content.Load<Texture2D>(@"Obstacles/Helicopter -- V1"),
                    Vector2.Zero, new Point(111, 37), 10, new Point(0, 0), new Point(4, 1),
                    Vector2.Zero,100, new Rectangle(800, 250, 200, 200), 6);
                    position = new Vector2(Game.GraphicsDevice.PresentationParameters.BackBufferWidth, 72);
                    speed = new Vector2(-5, 0);
                    randomEnemy.spritePosition = position;
                    randomEnemy.spriteSpeed = speed;
                    spriteList.Add(randomEnemy);
                    break;
                ///   8 == Reserved for Obstacles
                 case 8:
                    /* randomEnemy = new AutomatedSprite(SPECIFICS HERE);
                     position = new Vector2(Game.GraphicsDevice.PresentationParameters.BackBufferWidth, 268);
                     speed = new Vector2(-5, 0);
                     randomEnemy.spritePosition = position;
                     randomEnemy.spriteSpeed = speed;
                     spriteList.Add(randomEnemy);*/
                    break;
                ///   9 == Reserved for Obstacles
                 case 9:
                    /* randomEnemy = new AutomatedSprite(SPECIFICS HERE);
                     position = new Vector2(Game.GraphicsDevice.PresentationParameters.BackBufferWidth, 268);
                     speed = new Vector2(-5, 0);
                     randomEnemy.spritePosition = position;
                     randomEnemy.spriteSpeed = speed;
                     spriteList.Add(randomEnemy);*/
                    break;
                ///   10 == Reserved for Obstacles
                 case 10:
                    /* randomEnemy = new AutomatedSprite(SPECIFICS HERE);
                     position = new Vector2(Game.GraphicsDevice.PresentationParameters.BackBufferWidth, 268);
                     speed = new Vector2(-5, 0);
                     randomEnemy.spritePosition = position;
                     randomEnemy.spriteSpeed = speed;
                     spriteList.Add(randomEnemy);*/
                    break;
                ///   11 == Reserved for Obstacles
                 case 11:
                    /* randomEnemy = new AutomatedSprite(SPECIFICS HERE);
                     position = new Vector2(Game.GraphicsDevice.PresentationParameters.BackBufferWidth, 268);
                     speed = new Vector2(-5, 0);
                     randomEnemy.spritePosition = position;
                     randomEnemy.spriteSpeed = speed;
                     spriteList.Add(randomEnemy);*/
                    break;
                ///   12 == Reserved for Obstacles
                 case 12:
                    /* randomEnemy = new AutomatedSprite(SPECIFICS HERE);
                     position = new Vector2(Game.GraphicsDevice.PresentationParameters.BackBufferWidth, 268);
                     speed = new Vector2(-5, 0);
                     randomEnemy.spritePosition = position;
                     randomEnemy.spriteSpeed = speed;
                     spriteList.Add(randomEnemy);*/
                    break;
                ///   13 == Reserved for Obstacles
                 case 13:
                    /* randomEnemy = new AutomatedSprite(SPECIFICS HERE);
                     position = new Vector2(Game.GraphicsDevice.PresentationParameters.BackBufferWidth, 268);
                     speed = new Vector2(-5, 0);
                     randomEnemy.spritePosition = position;
                     randomEnemy.spriteSpeed = speed;
                     spriteList.Add(randomEnemy);*/
                    break;
                ///   14 == Reserved for Obstacles
                 case 14:
                    /* randomEnemy = new AutomatedSprite(SPECIFICS HERE);
                     position = new Vector2(Game.GraphicsDevice.PresentationParameters.BackBufferWidth, 268);
                     speed = new Vector2(-5, 0);
                     randomEnemy.spritePosition = position;
                     randomEnemy.spriteSpeed = speed;
                     spriteList.Add(randomEnemy);*/
                    break;
                ///   15 == Reserved for Obstacles
                 case 15:
                    /* randomEnemy = new AutomatedSprite(SPECIFICS HERE);
                     position = new Vector2(Game.GraphicsDevice.PresentationParameters.BackBufferWidth, 268);
                     speed = new Vector2(-5, 0);
                     randomEnemy.spritePosition = position;
                     randomEnemy.spriteSpeed = speed;
                     spriteList.Add(randomEnemy);*/
                    break;
                ///   16 == Reserved for Obstacles
                 case 16:
                    /* randomEnemy = new AutomatedSprite(SPECIFICS HERE);
                     position = new Vector2(Game.GraphicsDevice.PresentationParameters.BackBufferWidth, 268);
                     speed = new Vector2(-5, 0);
                     randomEnemy.spritePosition = position;
                     randomEnemy.spriteSpeed = speed;
                     spriteList.Add(randomEnemy);*/
                    break;
                ///   17 == Reserved for Obstacles
                 case 17:
                    /* randomEnemy = new AutomatedSprite(SPECIFICS HERE);
                     position = new Vector2(Game.GraphicsDevice.PresentationParameters.BackBufferWidth, 268);
                     speed = new Vector2(-5, 0);
                     randomEnemy.spritePosition = position;
                     randomEnemy.spriteSpeed = speed;
                     spriteList.Add(randomEnemy);*/
                    break;
                ///   18 == Reserved for Obstacles
                 case 18:
                    /* randomEnemy = new AutomatedSprite(SPECIFICS HERE);
                     position = new Vector2(Game.GraphicsDevice.PresentationParameters.BackBufferWidth, 268);
                     speed = new Vector2(-5, 0);
                     randomEnemy.spritePosition = position;
                     randomEnemy.spriteSpeed = speed;
                     spriteList.Add(randomEnemy);*/
                    break;
                ///   19 == Dark Blue Bird (Food)
                 case 19:
                        randomEnemy = new AutomatedSprite(Game.Content.Load<Texture2D>(@"Food/Dark Blue Small Bird Sprite - v2"),
                        Vector2.Zero, new Point(75, 75), 10, new Point(0, 0), new Point(3, 3),
                        Vector2.Zero, 100, new Rectangle(800, 250, 200, 200), 19);
                        position = new Vector2(Game.GraphicsDevice.PresentationParameters.BackBufferWidth, Game1.rnd.Next(50, 300));
                        speed = new Vector2(-5, 0);
                        randomEnemy.spritePosition = position;
                        randomEnemy.spriteSpeed = speed;
                        spriteList.Add(randomEnemy);
                    break;
                ///   20 == Green Bird (Food)
                 case 20:
                        randomEnemy = new AutomatedSprite(Game.Content.Load<Texture2D>(@"Food/Green Small Bird Sprite - v2"),
                        Vector2.Zero, new Point(75, 75), 10, new Point(0, 0), new Point(3, 3),
                        Vector2.Zero, 100, new Rectangle(800, 250, 200, 200), 20);
                        position = new Vector2(Game.GraphicsDevice.PresentationParameters.BackBufferWidth, Game1.rnd.Next(50, 300));
                        speed = new Vector2(-5, 0);
                        randomEnemy.spritePosition = position;
                        randomEnemy.spriteSpeed = speed;
                        spriteList.Add(randomEnemy);
                    break;
                ///   21 == Light Blue Bird (Food)
                 case 21:
                        randomEnemy = new AutomatedSprite(Game.Content.Load<Texture2D>(@"Food/Light Blue Smaller Bird Sprite - v2"),
                        Vector2.Zero, new Point(75, 75), 10, new Point(0, 0), new Point(3, 3),
                        Vector2.Zero, 100, new Rectangle(800, 250, 200, 200), 21);
                        position = new Vector2(Game.GraphicsDevice.PresentationParameters.BackBufferWidth, Game1.rnd.Next(50, 300));
                        speed = new Vector2(-5, 0);
                        randomEnemy.spritePosition = position;
                        randomEnemy.spriteSpeed = speed;
                        spriteList.Add(randomEnemy);
                    break;
                ///   22 == Reserved for Obstacle (Food)
                 case 22:
                    /* randomEnemy = new AutomatedSprite(SPECIFICS HERE);
                     position = new Vector2(Game.GraphicsDevice.PresentationParameters.BackBufferWidth, 268);
                     speed = new Vector2(-5, 0);
                     randomEnemy.spritePosition = position;
                     randomEnemy.spriteSpeed = speed;
                     spriteList.Add(randomEnemy);*/
                    break;
            }
            spawnComplete = false; // Sets the spawn for the next Method call
        }


        //Refactored Update method to make Update method cleaner
        protected void UpdateSprites(GameTime gameTime)
        {
            player.Update(gameTime, Game.Window.ClientBounds);
            //update all Automated Sprites
            for (int i = 0; i < spriteList.Count; ++i)
            {
                Sprite s = spriteList[i];

                s.Update(gameTime, Game.Window.ClientBounds);
                //Remove object if has moved left of the screen | See Game1.cs and HUDManager.cs for more Info
                if (s.IsOutOfbounds(Game.Window.ClientBounds))
                {
                    Game1.obstacleOutOfBounds = true;
                    Game1.typeOfObstacleOutOfBounds = spriteList[i].obstacleType;
                    spriteList.RemoveAt(i);
                    --i;
                }
                //if the player loses, go to the game over screen, and delete all of the automated sprites from the playing screen
                if (Game1.endGame == true)
                {
                    if (i >= 0)
                    {
                        spriteList.RemoveAt(i);
                        --i;
                    }

                }
            }
        }

        #endregion

        //Loads the Superb Hawk Sprite for game initialization
        protected override void LoadContent()
        {
            spriteBatch = new SpriteBatch(Game.GraphicsDevice);
            // Load Superb Hawk Sprite 
            player = new UserControlledSprite(
                Game.Content.Load<Texture2D>(@"Superb Hawk/Superb Hawk Character Sprite - v3"),
                Vector2.Zero, new Point(100, 100), 10, new Point(0, 0),
                new Point(3, 3), new Vector2(6, 6), new Rectangle(0,0,0,0));
        }

        // Update Method
        public void Update(GameTime gameTime, int distTraveled)
        {
            // DEBUG INFO
            Game1.nextEnemySpawn = (short)nextSpawnTime;

            //nextSpawnTime -= gameTime.ElapsedGameTime.Milliseconds;
            this.spriteSpawnRandomizer(distTraveled);
            if (nextSpawnTime < 0)
            {
                SpawnEnemy();
            }
            
            UpdateSprites(gameTime);

            // Collision Detection -- Sends Info to Game 1 where HUDManager is listening for Collision 
            for(int i = 0; i< spriteList.Count; i++)
            {
             if(spriteList[i].collisionRect.Intersects(player.collisionRect))
                {
                    if (Game1.waitTimebetweenCollision <= 0)
                    {
                        Game1.collision = true;
                        Game1.typeOfObstacleCollision = spriteList[i].obstacleType;
                        // Remove Food obstacles
                        if (spriteList[i].obstacleType == 19 || spriteList[i].obstacleType == 20 || spriteList[i].obstacleType == 21 || spriteList[i].obstacleType == 21) 
                        { 
                            spriteList.RemoveAt(i);
                        }
                        Game1.waitTimebetweenCollision = 120;
                    }
                }
             }
            base.Update(gameTime);
        }


        // Controls the random part of the algorithm of selecting and displaying sprites
        private void spriteSpawnRandomizer(int DistTraveled)
        {
            // Create time for next background change | Otherwise counts down for next background change
            if (nextSpawnTime == 0)
            {
                SpawnEnemy();
                nextSpawnTime = Game1.rnd.Next(enemyMinTimeSpawn[currentDifficulty], enemyMaxTimeSpawn[currentDifficulty]);
            }
            else
            {
                nextSpawnTime--;
            }

            // Control difficulty Scalation || Auto disable when max difficulty reached
            if (disableDifficulty == false)
            {
                if (difficultyCounter == difficultyScalator)
                {
                    difficultyCounter = 0;
                    if (currentDifficulty < maxDifficulty)
                    {
                        currentDifficulty++;
                    }
                    else
                    {
                        disableDifficulty = true;
                    }
                }
                else { difficultyCounter++; }
            }
        }

        // Draw Method
        public override void Draw(GameTime gameTime)
        {
            spriteBatch.Begin(SpriteSortMode.BackToFront, BlendState.AlphaBlend);
            //Draw SuperbHawk
            player.Draw(gameTime, spriteBatch);
            //Draw all AutomatedSprites
            foreach (Sprite s in spriteList) { s.Draw(gameTime, spriteBatch); }
            spriteBatch.End();
            base.Draw(gameTime);
        } // End Draw()
    } // End Class
} // End Namespace