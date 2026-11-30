// Readable reference copy - original obfuscated name: §_-Xl§.§_-bX§
package levels
{
   import flash.display.BitmapData;
   
   public class LevelScenery
   {
      
      private var _type:Number;
      
      public var bitmapData:BitmapData;
      
      public function LevelScenery(param1:Number)
      {
         super();
         if(this.isValidType(param1))
         {
            this._type = param1;
            return;
         }
         throw new Error("Brick failed to set to invalid type: " + param1);
      }
      
      private function isValidType(param1:Number) : Boolean
      {
         return true;
      }
      
      public function get type() : Number
      {
         return this._type;
      }
   }
}

