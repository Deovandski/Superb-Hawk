using System;
///
/// CSCI 313 - Section 1
/// Developed by The C Team  
/// -----MEMBERS------------ 
//   Skibinski Jr., Deovandski
/// ------------------------ 
/// Class: Program.cs
/// Functionality: Instantiate Game1 class
/// Additional Details: --
/// 
namespace Superb_Hawk
{
#if WINDOWS || XBOX
    static class Program
    {
        /// <summary>
        /// The main entry point for the application.
        /// </summary>
        static void Main(string[] args)
        {
            using (Game1 game = new Game1())
            {
                game.Run();
            }
        }
    }
#endif
}

