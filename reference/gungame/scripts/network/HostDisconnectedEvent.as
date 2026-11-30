// Readable reference copy - original obfuscated name: §_-hn§.§_-O6§
package network
{
   import flash.events.Event;
   
   public class HostDisconnectedEvent extends Event
   {
      
      public static const HOST_DISCONNECTED:String = "hostDisconnected";
      
      public function HostDisconnectedEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
      
      override public function clone() : Event
      {
         return new HostDisconnectedEvent(type,bubbles,cancelable);
      }
   }
}

