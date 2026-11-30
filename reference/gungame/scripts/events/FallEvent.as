// Readable reference copy - original obfuscated name: events.§_-Mh§
package events
{
   import flash.events.Event;
   
   public class FallEvent extends Event
   {
      
      public static const FALLEN_OFF_BOTTOM:String = "fallenOffBottom";
      
      public static const FALL_DAMAGE:String = "fallDamage";
      
      public var championID:Number;
      
      public var amount:Number;
      
      public function FallEvent(param1:String, param2:Number, param3:Number, param4:Boolean = false, param5:Boolean = false)
      {
         super(param1,param4,param5);
         this.championID = param2;
         this.amount = param3;
      }
      
      override public function clone() : Event
      {
         return new FallEvent(type,this.championID,this.amount,bubbles,cancelable);
      }
   }
}

