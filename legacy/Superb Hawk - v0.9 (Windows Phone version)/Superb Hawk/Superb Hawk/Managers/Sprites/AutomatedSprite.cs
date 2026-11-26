using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using Microsoft.Xna.Framework;
using Microsoft.Xna.Framework.Graphics;
///
/// CSCI 313 - Section 1
/// Developed by The C Team  
/// -----MEMBERS------------ 
//   Skibinski Jr., Deovandski
/// ------------------------ 
/// Class: AutomatedSprite.cs
/// Functionality: Provides functionality and automated control for Obstacles.
/// Additional Details: Inherits Sprite Class
/// 
namespace Superb_Hawk
{
    //for the Sprites and objects not controlled by the player
    class AutomatedSprite:Sprite
    {
        //AutomatedSprite method not containing millisecondsPerFrame
        public AutomatedSprite(Texture2D textureImage, Vector2 spritePosition,
            Point spriteFrameSize, byte collisionOffset, Point spriteCurrentFrame,
            Point sheetSize, Vector2 speed, Rectangle rectangle, byte scoreValue)
            : base(textureImage, spritePosition, spriteFrameSize,
            collisionOffset, spriteCurrentFrame, sheetSize,speed, rectangle, scoreValue) {}
        
        //AutomatedSprite method containing millisecondsPerFrame
        public AutomatedSprite(Texture2D textureImage, Vector2 spritePosition,
            Point spriteFrameSize, byte collisionOffset, Point spriteCurrentFrame,
            Point sheetSize, Vector2 speed, short millisecondsPerFrame, 
            Rectangle rectangle, byte scoreValue)
            : base(textureImage, spritePosition, spriteFrameSize,
            collisionOffset, spriteCurrentFrame, sheetSize, speed,
            millisecondsPerFrame, rectangle, scoreValue) {}

        public override Vector2 direction
        {
            get { return spriteSpeed; }
        }

        public override void Update(GameTime gameTime, Rectangle clientBounds)
        {
            spritePosition += direction;

            base.Update(gameTime, clientBounds);
        }
    }
}
