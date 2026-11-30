// Readable reference copy - original obfuscated name: §_-hn§.§_-Lj§
package network
{
   import flash.events.Event;
   
   public class RoomCreatedEvent extends Event
   {
      
      public static const ROOM_CREATED:String = "roomCreated";
      
      public var hostPeerID:String;
      
      public function RoomCreatedEvent(param1:String, param2:String, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.hostPeerID = param2;
      }
      
      override public function clone() : Event
      {
         return new RoomCreatedEvent(type,this.hostPeerID,bubbles,cancelable);
      }
   }
}

