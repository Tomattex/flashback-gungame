// Readable reference copy - original obfuscated name: events.§_-4I§
package events
{
   import flash.events.Event;
   
   public class CheckboxEvent extends Event
   {
      
      public static const CHANGED:String = "checkboxchanged";
      
      public var on:Boolean;
      
      public function CheckboxEvent(param1:String, param2:Boolean, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.on = param2;
      }
      
      override public function clone() : Event
      {
         return new CheckboxEvent(type,this.on,bubbles,cancelable);
      }
   }
}

