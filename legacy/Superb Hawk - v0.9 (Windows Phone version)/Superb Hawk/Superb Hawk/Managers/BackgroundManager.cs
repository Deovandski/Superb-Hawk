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
/// Class: BackgroundManager.cs
/// Functionality: Manages Background
/// Additional Details: 
///             
/// Multiple background Algorithm
/// Developed by Deovandski
/// 
/// --- Background Summary---
///   0 == Forest Background
///   1 == Desert Background
///   2 == City Background
/// -------------------------
/// 
/// TODO: Oraganize  upcomingBackground so that it does not repeat the same background...
namespace Superb_Hawk
{
    /// <summary>
    /// This is a game component that implements IUpdateable.
    /// </summary>
    public class BackgroundManager : Microsoft.Xna.Framework.DrawableGameComponent
    {
        Texture2D tempTexture;

        // Backgrounds - Pack 1
        Backgrounds.Scrolling forestBackground_X_0;
        Backgrounds.Scrolling desertBackground_X_0;
        Backgrounds.Scrolling cityBackground_X_0;

        // Backgrounds - Pack 2
        Backgrounds.Scrolling forestBackground_X_800;
        Backgrounds.Scrolling desertBackground_X_800;
        Backgrounds.Scrolling cityBackground_X_800;

        // Background Control
        private Boolean isForestBackgroundBeingUsed = true;
        private Boolean isDesertBackgroundBeingUsed = false;
        private Boolean isCityBackgroundBeingUsed = false;
        private Boolean backgroundDeleted_X_0 = false;
        private Boolean backgroundDeleted_X_800 = false;
        private sbyte upcomingBackground = 0;
        private sbyte CurrentBackgroundReplicator_Counter = 0;
        private sbyte BackgroundCounterLimit = 0;

        // Background List
        List<Backgrounds.Scrolling> background_X_0_List = new List<Backgrounds.Scrolling>();
        List<Backgrounds.Scrolling> background_X_800_List = new List<Backgrounds.Scrolling>();

        // Random Controller
        sbyte[] backgroundRandomReplicatorLimit = new sbyte[] { 2, 4, 6 };
        sbyte[] upcomingCackgroundRandomizerControl_Forest = new sbyte[] { 1,2 };
        sbyte[] upcomingCackgroundRandomizerControl_Desert = new sbyte[] { 0,2 };
        sbyte[] upcomingCackgroundRandomizerControl_City = new sbyte[] { 0,1 }; 

        public BackgroundManager(Game1 game)
            : base(game)
        {
            // TODO: Construct any child components here
        }

        protected override void LoadContent()
        {
            // ----------BG LOAD---------- //
            tempTexture = Game.Content.Load<Texture2D>("Backgrounds/FlorestBackground - V2");
            forestBackground_X_0 = new Backgrounds.Scrolling(tempTexture, new Rectangle(0, 0, 800, 500), 0);
            forestBackground_X_800 = new Backgrounds.Scrolling(tempTexture, new Rectangle(800, 0, 800, 500), 0);
            tempTexture = Game.Content.Load<Texture2D>("Backgrounds/DesertBackground - V2");
            desertBackground_X_0 = new Backgrounds.Scrolling(tempTexture, new Rectangle(0, 0, 800, 500), 1);
            desertBackground_X_800 = new Backgrounds.Scrolling(tempTexture, new Rectangle(800, 0, 800, 500), 1);
            tempTexture = Game.Content.Load<Texture2D>("Backgrounds/CityBackground - V2");
            cityBackground_X_0 = new Backgrounds.Scrolling(tempTexture, new Rectangle(0, 0, 800, 500),2);
            cityBackground_X_800 = new Backgrounds.Scrolling(tempTexture, new Rectangle(800, 0, 800, 500),2);

            // ----------BL LOAD---------- //

            // Initial Background Pack  
            for (int i = 0; i <= 2; i++) 
            {
                background_X_0_List.Add(forestBackground_X_0);
                background_X_800_List.Add(forestBackground_X_800);
                Game1.backgroundUsed_0_List.Add(0);
                Game1.backgroundUsed_800_List.Add(0);
            }
            // DEBUG/Hardcode initial Backgrounds here
        }

        // Automated Code | Initialization
        public override void Initialize()
        {
            base.Initialize();
        }

        // Allows the game component to update itself.
        public void Update(GameTime gameTime, int distTraveled)
        {
            // Background Randomizer control
            this.backgroundRandomizer(distTraveled);

            // Check if background_X_0_List[0].rectangle.X == -800
            if (background_X_0_List[0].rectangle.X + background_X_0_List[0].texture.Width == 0)
            {
                // Confirm removal for Background Randomizer
                backgroundDeleted_X_0 = true;
                background_X_0_List.RemoveAt(0);
                Game1.backgroundUsed_0_List.RemoveAt(0);
                // Setup for background_X_0_List[1] as now it became background_X_0_List[0]
                background_X_0_List[0].rectangle.X = background_X_800_List[0].rectangle.X + background_X_800_List[0].texture.Width;
               
            }
            // Check if background_X_800_List[0].rectangle.X == -800
            if (background_X_800_List[0].rectangle.X + background_X_800_List[0].texture.Width == 0)
            {
                // Confirm removal for Background Randomizer
                backgroundDeleted_X_800 = true;
                background_X_800_List.RemoveAt(0);
                Game1.backgroundUsed_800_List.RemoveAt(0);
                // Setup for background_X_800_List[1] as now it became background_X_800_List[0]
                background_X_800_List[0].rectangle.X = background_X_0_List[0].rectangle.X + background_X_0_List[0].texture.Width;
            }

            // Update background movement || rectangle.X - 5 || per call
            background_X_0_List[0].Update();
            background_X_800_List[0].Update();
       
            // Base Update
            base.Update(gameTime);
        }

        // Draw Method
        public void Draw(GameTime gametime, SpriteBatch spritebatch)
        {
            background_X_0_List[0].Draw(spritebatch);
            background_X_800_List[0].Draw(spritebatch);
        }

         // Controls the random part of the algorithm of background selection
        private void backgroundRandomizer(int DistTraveled)
        {
            // Changes the limit that a background will be repeated
            if (CurrentBackgroundReplicator_Counter == 0) 
            {
                BackgroundCounterLimit = backgroundRandomReplicatorLimit[(sbyte)Game1.rnd.Next(0, backgroundRandomReplicatorLimit.Length)];
                if (Game1.backgroundUsed_0_List[0] == 0 || Game1.backgroundUsed_800_List[0] == 0)
                {
                    upcomingBackground = upcomingCackgroundRandomizerControl_Forest[(sbyte)Game1.rnd.Next(0, upcomingCackgroundRandomizerControl_Forest.Length)];
                }
                if (Game1.backgroundUsed_0_List[0] == 1 || Game1.backgroundUsed_800_List[0] == 1)
                {
                    upcomingBackground = upcomingCackgroundRandomizerControl_Desert[(sbyte)Game1.rnd.Next(0, upcomingCackgroundRandomizerControl_Desert.Length)];
                }
                if (Game1.backgroundUsed_0_List[0] == 2 || Game1.backgroundUsed_800_List[0] == 2)
                {
                    upcomingBackground = upcomingCackgroundRandomizerControl_City[(sbyte)Game1.rnd.Next(0, upcomingCackgroundRandomizerControl_City.Length)];
                }
            }

            // Handle the creation of new backgrounds when a background at list_X_0 has been deleted
            if (backgroundDeleted_X_0 == true) 
            {
                // Replicate forest Backgrounds
                if (isForestBackgroundBeingUsed == true && CurrentBackgroundReplicator_Counter <= BackgroundCounterLimit)
                {
                    background_X_0_List.Add(forestBackground_X_0);
                    Game1.backgroundUsed_0_List.Add(0);
                    CurrentBackgroundReplicator_Counter++;
                }
                // Replicate Desert Backgrounds
                if (isDesertBackgroundBeingUsed == true && CurrentBackgroundReplicator_Counter <= BackgroundCounterLimit)
                {
                    background_X_0_List.Add(desertBackground_X_0);
                    Game1.backgroundUsed_0_List.Add(1);
                    CurrentBackgroundReplicator_Counter++;
                }
                // Replicate City Backgrounds
                if (isCityBackgroundBeingUsed == true && CurrentBackgroundReplicator_Counter <= BackgroundCounterLimit)
                {
                    background_X_0_List.Add(cityBackground_X_0);
                    Game1.backgroundUsed_0_List.Add(2);
                    CurrentBackgroundReplicator_Counter++;
                }
                // Prepares the variable to be set again by the Update method. 
                backgroundDeleted_X_0 = false;
            }

            // Handle the creation of new backgrounds when a background at list_X_800 has been deleted
            if (backgroundDeleted_X_800 == true)
            {
                // Replicate forest Backgrounds
                if (isForestBackgroundBeingUsed == true && CurrentBackgroundReplicator_Counter <= BackgroundCounterLimit)
                {
                    background_X_800_List.Add(forestBackground_X_800);
                    Game1.backgroundUsed_800_List.Add(0);
                    CurrentBackgroundReplicator_Counter++;
                }
                // Replicate Desert Backgrounds
                if (isDesertBackgroundBeingUsed == true && CurrentBackgroundReplicator_Counter <= BackgroundCounterLimit)
                {
                    background_X_800_List.Add(desertBackground_X_800);
                    Game1.backgroundUsed_800_List.Add(1);
                    CurrentBackgroundReplicator_Counter++;
                }
                // Replicate City Backgrounds
                if (isCityBackgroundBeingUsed == true && CurrentBackgroundReplicator_Counter <= BackgroundCounterLimit)
                {
                    background_X_800_List.Add(cityBackground_X_800);
                    Game1.backgroundUsed_800_List.Add(2);
                    CurrentBackgroundReplicator_Counter++;
                }
                // Prepares the variable to be set again by the Update method. 
                backgroundDeleted_X_800 = false;
            }

            // Call prepareUpcomingBackground() to setup the new background replication setting
            if (CurrentBackgroundReplicator_Counter == BackgroundCounterLimit) {prepareUpcomingBackground();}

        }

        // Particular method used by backgroundRandomizer to setup the new background replication setting
        private void prepareUpcomingBackground() 
        {
            // reset current background settings 
            isForestBackgroundBeingUsed = false;
            isDesertBackgroundBeingUsed = false;
            isCityBackgroundBeingUsed = false;
            CurrentBackgroundReplicator_Counter = 0;

            // sets up new settings for background replication
            if (upcomingBackground == 0) 
            {
                isForestBackgroundBeingUsed = true;
                upcomingBackground = -1;
            }
            if (upcomingBackground == 1)
            {
                isDesertBackgroundBeingUsed = true;
                upcomingBackground = -1;
            }
            if (upcomingBackground == 2)
            {
                isCityBackgroundBeingUsed = true;
                upcomingBackground = -1;
            }
        }
    }
}
