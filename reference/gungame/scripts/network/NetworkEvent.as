// Readable reference copy - original obfuscated name: §_-hn§.NetworkEvent
package network
{
   import flash.events.Event;
   
   public class NetworkEvent extends Event
   {
      
      public static const HOST_DISCONNECTED:String = "hostDisconneced";
      
      public static const CONNECTED_TO_HOST:String = "connectedToHost";
      
      public static const HOST_REFUSED_CONNECTION:String = "hostRefusedConnection";
      
      public static const CONNECTION_TIMEOUT:String = "connectionTimeout";
      
      public static const DATA_RECEIVED:String = "dataReceived";
      
      public var data:Object = new Object();
      
      public function NetworkEvent(param1:String, param2:Object = null, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.data = param2;
      }
      
      override public function clone() : Event
      {
         return new NetworkEvent(type,this.data,bubbles,cancelable);
      }
   }
}

