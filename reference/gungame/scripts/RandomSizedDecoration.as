// Readable reference copy - original obfuscated name: §_-go§
package
{
   import levels.LevelData;
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1587")]
   public class RandomSizedDecoration extends MovieClip
   {
      
      private var levelModel:LevelData;
      
      private var decorationSize:Number;
      
      private var decorationRandomA:Number;
      
      private var directionAngle:Number;
      
      private var decorationRandomB:Number;
      
      private var _xVelocity:Number;
      
      private var _yVelocity:Number;
      
      public function RandomSizedDecoration(param1:LevelData)
      {
         super();
         addEventListener(Event.ENTER_FRAME,this.stepFrame);
         this.levelModel = param1;
         this.decorationSize = Math.round(Math.random() * 22 + 11);
         this.decorationRandomA = Math.round(Math.random() * 5 + 5);
         this.directionAngle = Math.random() * 360;
         this.decorationRandomB = Math.random() * 5 + 5;
         this.width = this.decorationSize;
         this.height = this.decorationSize;
      }
      
      private function stepFrame(param1:Event) : *
      {
      }
      
      public function destroy() : *
      {
         this.levelModel = null;
      }
      
      public function get size() : Number
      {
         return this.decorationSize;
      }
   }
}

