using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using Microsoft.Xna.Framework;
using Microsoft.Xna.Framework.Graphics;
using Microsoft.Xna.Framework.Input;
using Microsoft.Xna.Framework.GamerServices;
using Microsoft.Xna.Framework.Content;
using Microsoft.Xna.Framework.Input.Touch;
using Microsoft.Xna.Framework.Media;
///
/// CSCI 313 - Section 1
/// Developed by The C Team  
/// -----MEMBERS------------ 
//   Skibinski Jr., Deovandski
/// ------------------------ 
/// Class: UserControlledSprite.cs
/// Functionality: Provides functionality and user control for Superb Hawk.
/// Additional Details: Inherits Sprite Class
/// 
namespace Superb_Hawk
{  
    class UserControlledSprite: Sprite
    {
        //variables
        MouseState mouseState;
        int gravity = 1;
        int wingLift = 2;
        int timeSinceLastWingFlap = 0;
       
        public UserControlledSprite(Texture2D textureImage, Vector2 superbHawkPosition,
            Point superbHawkFrameSize, byte collisionOffset, Point superbHawkCurrentFrame, Point sheetSize,
            Vector2 speed, Rectangle rectangle)
            : base(textureImage, superbHawkPosition, superbHawkFrameSize, collisionOffset,
            superbHawkCurrentFrame, sheetSize, speed, rectangle, 0)
        {
        }//end UserControlledSprite

        public UserControlledSprite(Texture2D textureImage, Vector2 position,
            Point frameSize, byte collisionOffset, Point currentFrame, Point sheetSize,
            Vector2 speed, short millisecondsPerFrame, Rectangle rectangle)
            : base(textureImage, position, frameSize, collisionOffset, currentFrame,
            sheetSize, speed, millisecondsPerFrame, rectangle, 0)
        {
        }//end UserControlledSprite containing millisecondsPerFrame

        //determines what to do if left mouse button is clicked or not. 
        public override Vector2 direction
        {
            get 
            {
                //declare inputDirection
                Vector2 inputDirection = Vector2.Zero;

                //if clicked, rise Hawk by wingLift value increasing until wingLift = 10, and assign gravity a value of 1
                if (mouseState.LeftButton == ButtonState.Pressed)
                {
                    inputDirection.Y -= wingLift; 
                    if (wingLift < 10) 
                    { 
                        wingLift++; 
                    }
                    gravity = 1;
                }
                else
                {   //if mouse not clicked, lower Hawk by gravity value increasing until gravity = 10, assign wingLift = 2.
                    inputDirection.Y += gravity;
                    timeSinceLastWingFlap++; 
                    wingLift = 0;
                    if (gravity < 10) 
                    { 
                        gravity++;
                        wingLift = 2;
                    }
                }
                //return value of inputDirection to direction
                return inputDirection;
                
            }//end get
        }//end Vector2 direction

        public override void Update(GameTime gameTime, Rectangle clientBounds)
        {
            //add direction to Hawk position
            spritePosition += direction;
            
            MouseState currMouseState = Mouse.GetState();
            if (currMouseState.X != mouseState.X ||
                currMouseState.Y != mouseState.Y)
            {
                spriteLastPosition = new Vector2(currMouseState.X, currMouseState.Y);
            }
            mouseState = currMouseState;        
           
            //keep Hawk sprite within the window's phone window
            if (spritePosition.Y < 0)
                spritePosition.Y = 0;
            if (spritePosition.Y > clientBounds.Height - 3.5F*frameSize.Y)
                spritePosition.Y = clientBounds.Height - 3.5F*frameSize.Y;
  
            base.Update(gameTime, clientBounds);
        } // End Update
    } // End Class
} // End Namespace
