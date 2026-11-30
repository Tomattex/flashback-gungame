// Readable reference copy - original obfuscated name: events.§_-UN§
package events
{
   import levels.LevelDataRaw;
   import flash.events.Event;
   
   public class LevelLoadedEvent extends Event
   {
      
      public static const LEVEL_LOADED:String = "levelLoaded";
      
      public var levelDataRaw:LevelDataRaw;
      
      public function LevelLoadedEvent(param1:String, param2:LevelDataRaw, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.levelDataRaw = param2;
      }
      
      override public function clone() : Event
      {
         return new LevelLoadedEvent(type,this.levelDataRaw,bubbles,cancelable);
      }
   }
}

