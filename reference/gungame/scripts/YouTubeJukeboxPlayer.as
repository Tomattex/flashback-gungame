// Readable reference copy - original obfuscated name: §_-I9§
package
{
   import adobe_serialization_json.JSON;
   import events.*;
   import flash.display.Loader;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.net.URLLoader;
   import flash.net.URLRequest;
   import flash.system.Security;
   
   public class YouTubeJukeboxPlayer extends Sprite
   {
      
      private var youtubeApiPlayer:Object;
      
      private var youtubePlayerLoader:Loader = new Loader();
      
      public var currentVideoID:String = "";
      
      private var playlist:Array;
      
      public var playlistIndex:Number;
      
      private var _loop:Boolean;
      
      private var isPlayerReady:Boolean = false;
      
      public var isVideoPlaying:Boolean = false;
      
      public function YouTubeJukeboxPlayer()
      {
         super();
         this.playlist = new Array();
         this.playlistIndex = 0;
         this._loop = false;
         Security.allowDomain("www.youtube.com");
         this.youtubePlayerLoader.load(new URLRequest("http://www.youtube.com/apiplayer?version=3"));
         this.youtubePlayerLoader.contentLoaderInfo.addEventListener(Event.INIT,this.onPlayerLoaderInit);
      }
      
      private function onPlayerLoaderInit(param1:Event) : void
      {
         this.youtubeApiPlayer = this.youtubePlayerLoader.content;
         this.youtubeApiPlayer.addEventListener("onReady",this.onPlayerReady);
      }
      
      private function onPlayerReady(param1:Event) : void
      {
         this.youtubeApiPlayer.setVolume(70);
         this.youtubeApiPlayer.addEventListener("onStateChange",this.onPlayerStateChange);
         this.isPlayerReady = true;
      }
      
      public function addToPlaylist(param1:String) : *
      {
         this.playlist.push(param1);
      }
      
      public function playLastQueued() : *
      {
         this.playQueueIndex(this.playlist[this.playlist.length - 1]);
      }
      
      public function playNext() : *
      {
         var _loc1_:* = this.playlistIndex + 1;
         if(_loc1_ >= this.playlist.length)
         {
            _loc1_ = this.playlist.length - 1;
         }
         if(_loc1_ != this.playlistIndex && _loc1_ >= 0)
         {
            this.playlistIndex = _loc1_;
            this.playVideoID(this.playlist[this.playlistIndex]);
         }
      }
      
      public function playPrevious() : *
      {
         var _loc1_:* = this.playlistIndex - 1;
         if(_loc1_ < 0)
         {
            _loc1_ = 0;
         }
         if(_loc1_ != this.playlistIndex)
         {
            this.playlistIndex = _loc1_;
            this.playVideoID(this.playlist[this.playlistIndex]);
         }
      }
      
      public function stopJukebox() : *
      {
         this.youtubeApiPlayer.stopVideo();
         this.isVideoPlaying = false;
         GunGameMain.musicManager.fadeIn();
         if(GameSession.localPlayerIndex == 0)
         {
            GameSession.networkEngine.sendStream.send("recvStopSong");
         }
      }
      
      public function playQueueIndex(param1:Number) : *
      {
         this.playlistIndex = this.playlist.length - 1;
         this.playVideoID(this.playlist[this.playlistIndex]);
      }
      
      public function playVideoID(param1:String, param2:Number = 0) : *
      {
         var loader:URLLoader;
         var loadJSON:Function = null;
         var id:String = param1;
         var time:Number = param2;
         loadJSON = function(param1:Event):*
         {
            var _loc2_:Object = JSON.decode(param1.target.data);
            var _loc3_:String = _loc2_.items[0].snippet.title;
            dispatchEvent(new VideoTitleEvent(VideoTitleEvent.GOT_TITLE,_loc3_));
         };
         GunGameMain.musicManager.fadeOut();
         this.youtubeApiPlayer.cueVideoById(id,time);
         if(!SoundManager.isMuted)
         {
            this.youtubeApiPlayer.playVideo();
         }
         this.currentVideoID = id;
         this.isVideoPlaying = true;
         loader = new URLLoader();
         loader.addEventListener(Event.COMPLETE,loadJSON);
         loader.load(new URLRequest("https://www.googleapis.com/youtube/v3/videos?part=snippet&id=" + id + "&key=" + BottomBar.youtubeApiKey));
         if(GameSession.localPlayerIndex == 0)
         {
            GameSession.networkEngine.sendStream.send("recvJukeBoxSong",id);
         }
         dispatchEvent(new Event("startedPlaying"));
      }
      
      private function onPlayerStateChange(param1:Event) : *
      {
         var _loc2_:String = String(Object(param1).data);
         if(_loc2_ == "0" && this.currentVideoID != "")
         {
            GunGameMain.musicManager.fadeIn();
         }
         if(_loc2_ == "0" || _loc2_ == "-1")
         {
            dispatchEvent(new Event("finishedPlaying"));
         }
         if(_loc2_ == "0")
         {
            this.isVideoPlaying = false;
         }
         if(_loc2_ == "0" && GameSession.localPlayerIndex == 0)
         {
            if(this._loop)
            {
               this.playVideoID(this.currentVideoID);
            }
            else if(this.playlistIndex < this.playlist.length - 1)
            {
               ++this.playlistIndex;
               this.playQueueIndex(this.playlistIndex);
            }
         }
      }
      
      public function getPlaybackTime() : Number
      {
         if(Boolean(this.youtubeApiPlayer) && this.isPlayerReady)
         {
            return this.youtubeApiPlayer.getCurrentTime();
         }
         return 0;
      }
      
      public function getVideoDuration() : Number
      {
         if(Boolean(this.youtubeApiPlayer) && this.isPlayerReady)
         {
            return this.youtubeApiPlayer.getDuration();
         }
         return 0;
      }
      
      public function get loop() : Boolean
      {
         return this._loop;
      }
      
      public function set loop(param1:Boolean) : *
      {
         this._loop = param1;
      }
      
      public function set volume(param1:Number) : *
      {
         this.youtubeApiPlayer.setVolume(param1);
      }
      
      public function get volume() : Number
      {
         return this.youtubeApiPlayer.getVolume();
      }
      
      public function destroy() : *
      {
         if(this.youtubeApiPlayer)
         {
            try
            {
               this.youtubeApiPlayer.destroy();
            }
            catch(e:Error)
            {
            }
            this.youtubeApiPlayer.removeEventListener("onReady",this.onPlayerReady);
         }
         this.youtubeApiPlayer = null;
         this.youtubePlayerLoader = null;
      }
   }
}

