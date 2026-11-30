// Readable reference copy - original obfuscated name: §_-R8§.§_-FK§
package emblems
{
   import flash.events.Event;
   
   public class ShapeSelectedEvent extends Event
   {
      
      public static const SELECTED:String = "shapeSelected";
      
      public var id:Number;
      
      public function ShapeSelectedEvent(param1:String, param2:Number, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.id = param2;
      }
      
      override public function clone() : Event
      {
         return new ShapeSelectedEvent(type,this.id,bubbles,cancelable);
      }
   }
}

