using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using Microsoft.Xna.Framework.Graphics;
using Microsoft.Xna.Framework;
///
/// CSCI 313 - Section 1
/// Developed by The C Team  
/// -----MEMBERS------------ 
//   Skibinski Jr., Deovandski
/// ------------------------ 
/// Class: Backgrounds.cs
/// Functionality: Provides Stamina Bar functionality for HUD
/// Additional Details: --
/// 
namespace Superb_Hawk
{
    class Stamina
    {
        //Variables
        public Texture2D texture;
        public Rectangle rectangle;

        // Contructor
        public Stamina(Texture2D newTexture, Rectangle newRectangle)
        {
            texture = newTexture;
            rectangle = newRectangle;
        }

        // Draw Method
            public void Draw(SpriteBatch spriteBatch)
        {
            spriteBatch.Draw(texture, rectangle, Color.White);
        }
    }
}
