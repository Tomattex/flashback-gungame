// Readable reference copy - original obfuscated name: events.§_-iW§
package events
{
   import flash.events.Event;
   
   public class ValueChangedEvent extends Event
   {
      
      public static const CHANGED:String = "changed";
      
      public var newValue:Number;
      
      public function ValueChangedEvent(param1:String, param2:Number, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.newValue = param2;
      }
      
      override public function clone() : Event
      {
         return new ValueChangedEvent(type,this.newValue,bubbles,cancelable);
      }
   }
}

