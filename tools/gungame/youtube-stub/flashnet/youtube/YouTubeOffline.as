package flashnet.youtube
{
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;

   /**
    * Offline stand-in for YouTube's retired AS3 API player
    * (http://www.youtube.com/apiplayer?version=3).
    *
    * Gungame's jukebox (§_-I9§) loads that player for every room and calls
    * it without null checks, so a missing player means TypeErrors and muted
    * background music. This answers the same API (§_-I9§.as:42-213) but
    * nothing can play: a started video "ends" after a moment, which makes
    * the jukebox fade the background music back in and move on.
    */
   public class YouTubeOffline extends Sprite
   {
      private var _volume:Number = 100;

      private var _pending:uint = 0;

      public function YouTubeOffline()
      {
         super();
         // The jukebox subscribes to onReady in its Event.INIT handler.
         setTimeout(this.dispatchEvent,250,new Event("onReady"));
      }

      public function setVolume(volume:Number) : void
      {
         this._volume = volume;
      }

      public function getVolume() : Number
      {
         return this._volume;
      }

      public function cueVideoById(videoId:String, startSeconds:Number = 0, quality:String = null) : void
      {
         this.cancel();
      }

      public function playVideo() : void
      {
         this.cancel();
         this._pending = setTimeout(this.ended,2000);
      }

      public function stopVideo() : void
      {
         this.cancel();
      }

      public function getCurrentTime() : Number
      {
         return 0;
      }

      public function getDuration() : Number
      {
         return 0;
      }

      public function destroy() : void
      {
         this.cancel();
      }

      private function ended() : void
      {
         this._pending = 0;
         this.dispatchEvent(new StateChangeEvent("onStateChange","0"));
      }

      private function cancel() : void
      {
         if(this._pending != 0)
         {
            clearTimeout(this._pending);
            this._pending = 0;
         }
      }
   }
}
