using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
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
/// Class: cButton.cs
/// Functionality: Button component for Main Menu
/// Additional Details: --
///
namespace Superb_Hawk
{
    class cButton
    {
        Texture2D texture;
        Vector2 position;
        Rectangle rectangle;

        Color colour = new Color(255, 255, 255, 255);

        public Vector2 size;

        public cButton(Texture2D newTexture, GraphicsDevice graphics)
        {
            texture = newTexture;

            // screenW = 800, screenH = 600
            // imgW = 100, imgH = 20

            size = new Vector2(graphics.Viewport.Width / 8, graphics.Viewport.Height / 12);
        }

        public cButton(Texture2D newTexture, GraphicsDevice graphics, int width, int height)
        {
            texture = newTexture;

            // screenW = 800, screenH = 600
            // imgW = 100, imgH = 20

            size = new Vector2(graphics.Viewport.Width / width, graphics.Viewport.Height / height);
        }

        public void setTexture(Texture2D newTexture)
        {
            texture = newTexture;
        }

        bool down;
        public bool isClicked;

        public void Update(MouseState mouse)
        {
            rectangle = new Rectangle((int)position.X, (int)position.Y,
                (int)size.X, (int)size.Y);

            Rectangle mouseRectangle = new Rectangle(mouse.X, mouse.Y, 1, 1);

            if (mouseRectangle.Intersects(rectangle))
            {
                if(colour.A == 255) down = false;
                if(colour.A == 0) down = true;
                if(down) colour.A += 3; else colour.A -= 3;
                if(mouse.LeftButton == ButtonState.Pressed) isClicked = true;
            }
            else if (colour.A < 255)
            {
                colour.A += 3;
                isClicked = false;
            }
        }

        public void setPosition(Vector2 newPosition)
        {
            position = newPosition;
        }

        public void Draw(SpriteBatch spriteBatch)
        {
            spriteBatch.Draw(texture,rectangle,colour);
        }
    } // End Class
} // End Namespace
