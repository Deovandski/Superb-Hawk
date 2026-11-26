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
/// Functionality: Provides functionality for Backgrounds
/// Additional Details: --
/// 
namespace Superb_Hawk
{
    class Backgrounds
    {
        public Texture2D texture;
        public Rectangle rectangle;
        public Int16 backgroundType;

        public void Draw(SpriteBatch spriteBatch)
        {
           
            spriteBatch.Draw(texture, rectangle, Color.White);
        }

        public class Scrolling : Backgrounds
        {
            public Scrolling(Texture2D newTexture, Rectangle newRectangle, Int16 BGType)
            {
                texture = newTexture;
                rectangle = newRectangle;
                backgroundType = BGType;
            }

            public void Update()
            {
                rectangle.X = rectangle.X - 5;
            }
        }
    } // End Class
} // End Namespace
