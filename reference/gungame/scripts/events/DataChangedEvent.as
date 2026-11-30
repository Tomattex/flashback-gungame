// Readable reference copy - original obfuscated name: events.§_-Dt§
package events
{
   import flash.events.Event;
   
   public class DataChangedEvent extends Event
   {
      
      public static const CHANGED:String = "changed";
      
      public var data:String;
      
      public function DataChangedEvent(param1:String, param2:String, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.data = param2;
      }
      
      override public function clone() : Event
      {
         return new DataChangedEvent(type,this.data,bubbles,cancelable);
      }
   }
}

