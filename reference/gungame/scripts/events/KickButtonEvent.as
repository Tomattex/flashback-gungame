// Readable reference copy - original obfuscated name: events.KickButtonEvent
package events
{
   import flash.events.Event;
   
   public class KickButtonEvent extends Event
   {
      
      public static const KICK_CLICKED:String = "kickClicked";
      
      public var targetUserID:Number;
      
      public function KickButtonEvent(param1:String, param2:Number, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.targetUserID = param2;
      }
      
      override public function clone() : Event
      {
         return new KickButtonEvent(type,this.targetUserID,bubbles,cancelable);
      }
   }
}

