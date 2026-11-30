// Readable reference copy - original obfuscated name: §_-hn§.§_-6r§
package network
{
   import flash.events.Event;
   
   public class PlayerDisconnectedEvent extends Event
   {
      
      public static const PLAYER_DISCONNECTED:String = "playerDisconnected";
      
      public var id:Number;
      
      public function PlayerDisconnectedEvent(param1:String, param2:Number, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.id = param2;
      }
      
      override public function clone() : Event
      {
         return new PlayerDisconnectedEvent(type,this.id,bubbles,cancelable);
      }
   }
}

