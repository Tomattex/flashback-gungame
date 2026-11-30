// Readable reference copy - original obfuscated name: §_-SC§.§_-1V§
package clock
{
   import flash.events.Event;
   
   public class ClockEvent extends Event
   {
      
      public static const CHANGE:String = "change";
      
      public var time:Number;
      
      public function ClockEvent(param1:String, param2:Number)
      {
         super(param1,true);
         this.time = param2;
      }
      
      override public function clone() : Event
      {
         return new ClockEvent(type,this.time);
      }
   }
}

