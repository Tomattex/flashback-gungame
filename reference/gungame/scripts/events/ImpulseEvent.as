// Readable reference copy - original obfuscated name: events.§_-nC§
package events
{
   import flash.events.Event;
   import flash.geom.Point;
   
   public class ImpulseEvent extends Event
   {
      
      public static const IMPULSE_FIRED:String = "impulseFired";
      
      public var position:Point;
      
      public function ImpulseEvent(param1:String, param2:Point, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.position = param2;
      }
      
      override public function clone() : Event
      {
         return new ImpulseEvent(type,this.position,bubbles,cancelable);
      }
   }
}

