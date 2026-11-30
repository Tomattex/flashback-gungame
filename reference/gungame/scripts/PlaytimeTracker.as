// Readable reference copy - original obfuscated name: §_-kf§
package
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.utils.clearInterval;
   import flash.utils.setInterval;
   
   public class PlaytimeTracker extends MovieClip
   {
      
      public static var idleTimeoutMs:Number = 240000;
      
      public static var minuteIntervalMs:Number = 60000;
      
      private var minutesPlayedInterval:*;
      
      private var idleInterval:*;
      
      private var _active:Boolean = true;
      
      public function PlaytimeTracker()
      {
         super();
         addEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
      }
      
      private function onAddedToStage(param1:Event) : *
      {
         removeEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
         stage.addEventListener(MouseEvent.CLICK,this.handleClick);
         this.idleInterval = setInterval(this.onPlayerIdle,idleTimeoutMs);
         this.minutesPlayedInterval = setInterval(this.onMinutePlayed,minuteIntervalMs);
      }
      
      private function onPlayerIdle() : *
      {
         clearInterval(this.minutesPlayedInterval);
         this._active = false;
      }
      
      private function onMinutePlayed() : *
      {
         GunGameMain.localPlayerAccount.playerStats.increaseMinsPlayed(1);
      }
      
      private function handleClick(param1:MouseEvent) : *
      {
         clearInterval(this.idleInterval);
         this.idleInterval = setInterval(this.onPlayerIdle,idleTimeoutMs);
         if(!this._active)
         {
            this._active = true;
            this.minutesPlayedInterval = setInterval(this.onMinutePlayed,minuteIntervalMs);
         }
      }
   }
}

