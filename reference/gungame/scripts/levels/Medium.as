// Readable reference copy - original obfuscated name: §_-Xl§.Medium
package levels
{
   import flash.display.BitmapData;
   
   public class Medium
   {
      
      private var _type:Number;
      
      public var bitmapData:BitmapData;
      
      public var water:Boolean;
      
      public var affectsLight:Boolean;
      
      public function Medium(param1:Number)
      {
         super();
         if(this.isValidType(param1))
         {
            this._type = param1;
            switch(param1)
            {
               case 1:
                  this.water = true;
                  this.affectsLight = true;
            }
            return;
         }
         throw new Error("Medium failed to set to invalid type: " + param1);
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

