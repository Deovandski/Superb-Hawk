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
/// Class: Sprite.cs
/// Functionality: Abstract Class (SuperClass of UserControlledSprite and AutomatedSprite)
/// Additional Details: --
/// 
namespace Superb_Hawk
{
    
    abstract class Sprite
    {
        //variables
        Texture2D textureImage;
        public Rectangle rectangle;
        protected Point frameSize;
        Point currentFrame ;
        Point spriteSheetSize;
        byte collisionOffset;
        short timeSinceLastFrame = 0;
        short millisecondsPerFrame;
        public const byte defaultMillisecondsPerFrame = 100;
        public Vector2 spriteSpeed;
        public Vector2 spritePosition;
        protected Vector2 spriteLastPosition;
        public byte obstacleType { get; protected set; }

        //constructor with defaultMillisecondPerFrame implemented
        public Sprite(Texture2D textureImage, Vector2 position, Point frameSize,
            byte collisionOffset, Point currentFrame, Point sheetSize, Vector2 speed, 
            Rectangle rectangle, byte obstacleType)
            : this(textureImage, position, frameSize, collisionOffset, currentFrame,
            sheetSize, speed, defaultMillisecondsPerFrame, rectangle, obstacleType)
        {
            this.textureImage = textureImage;
            this.spritePosition = position;
            this.frameSize = frameSize;
            this.collisionOffset = collisionOffset;
            this.currentFrame = currentFrame;
            this.spriteSheetSize = sheetSize;
            this.spriteSpeed = speed;
            this.rectangle = rectangle;
            this.obstacleType = obstacleType;
        }

        //constructor with custom millisecondPerFrame implemented
        public Sprite(Texture2D textureImage, Vector2 position, Point frameSize,
            byte collisionOffset, Point currentFrame, Point sheetSize, Vector2 speed, 
            short millisecondsPerFrame, Rectangle rectangle, byte obstacleType)
        {
            this.textureImage = textureImage;
            this.spritePosition = position;
            this.frameSize = frameSize;
            this.collisionOffset = collisionOffset;
            this.currentFrame = currentFrame;
            this.spriteSheetSize = sheetSize;
            this.spriteSpeed = speed;
            this.millisecondsPerFrame = millisecondsPerFrame;
            this.rectangle = rectangle;
            this.obstacleType = obstacleType;
        }

        //Keep track of sprites being left of the screen
        public bool IsOutOfbounds(Rectangle clientRect)
        {
            if (spritePosition.X < -150)
            {
                return true;
            }
            
             return false;
        }

        //Update Sprite
        public virtual void Update(GameTime gameTime, Rectangle clientBounds)
        {   
            timeSinceLastFrame += (short)gameTime.ElapsedGameTime.Milliseconds;
            if (timeSinceLastFrame > millisecondsPerFrame)
            {
                timeSinceLastFrame = 0;
                ++currentFrame.X;
                if (currentFrame.X >= spriteSheetSize.X)
                {
                    currentFrame.X = 0;
                    ++currentFrame.Y;
                    if (currentFrame.Y >= spriteSheetSize.Y)
                        currentFrame.Y = 0;
                }//end if .X
            }//end if timeSinceLastFrame
        }//end Update

        //Draw Sprite
        public virtual void Draw(GameTime gameTime, SpriteBatch spriteBatch)
        { 
            spriteBatch.Draw(textureImage, 
                spritePosition,
                new Rectangle(currentFrame.X * frameSize.X,
                    currentFrame.Y * frameSize.Y,
                    frameSize.X, frameSize.Y),
                    Color.White, 0, Vector2.Zero,
                    1f, SpriteEffects.None, 0);
        }//end Draw

        //Calls Direction
        public abstract Vector2 direction
        {
            get;
        }//end Vector2

        // Control Horizontal Sprite. Use only with automated sprites
        public void HorizontalScrollUpdate()
        {
            rectangle.X -= 5;
        }

      //calls collisionRect to determine if collision occured.
        public Rectangle collisionRect
        {
            get
            {
                return new Rectangle(
                    (int)spritePosition.X + collisionOffset,
                    (int)spritePosition.Y + collisionOffset,
                    frameSize.X - (collisionOffset * 2),
                    frameSize.Y - (collisionOffset * 2));
            }//end get
        }//end Rectangle
    }
}
