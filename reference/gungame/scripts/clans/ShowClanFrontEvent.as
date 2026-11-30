// Readable reference copy - original obfuscated name: §_-7V§.§_-lJ§
package clans
{
   import flash.events.Event;
   
   public class ShowClanFrontEvent extends Event
   {
      
      public static const SHOW_FRONT:String = "showfront";
      
      public var clanID:Number;
      
      public function ShowClanFrontEvent(param1:String, param2:Number, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.clanID = param2;
      }
      
      override public function clone() : Event
      {
         return new ShowClanFrontEvent(type,this.clanID,bubbles,cancelable);
      }
   }
}

