// Readable reference copy - original obfuscated name: §_-hn§.§_-Pi§
package network
{
   import flash.events.Event;
   
   public class JoinGameEvent extends Event
   {
      
      public static const JOIN_GAME:String = "joinGame";
      
      public var address:String;
      
      public function JoinGameEvent(param1:String, param2:String, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.address = param2;
      }
      
      override public function clone() : Event
      {
         return new JoinGameEvent(type,this.address,bubbles,cancelable);
      }
   }
}

