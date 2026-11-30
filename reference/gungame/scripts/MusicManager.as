// Readable reference copy - original obfuscated name: §_-jp§
package
{
   import caurina_transitions.Tweener;
   import flash.events.Event;
   import flash.media.Sound;
   import flash.media.SoundChannel;
   import flash.media.SoundLoaderContext;
   import flash.media.SoundTransform;
   import flash.net.URLRequest;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   
   public class MusicManager
   {
      
      private var musicTransform:* = new SoundTransform();
      
      private var ambientReplayTimeout:*;
      
      private var ambientTrack:Sound = new Sound();
      
      private var ambientChannel:SoundChannel = new SoundChannel();
      
      private var electronicTrack:Sound = new Sound();
      
      private var electronicChannel:SoundChannel = new SoundChannel();
      
      private var sadTrack:Sound = new Sound();
      
      private var sadChannel:SoundChannel = new SoundChannel();
      
      public function MusicManager()
      {
         super();
         this.musicTransform.volume = Settings.ambientMusicLevel;
         this.playAmbientTrack();
      }
      
      public function playAmbientTrack() : *
      {
         var _loc1_:URLRequest = new URLRequest("http://www.multiplayer.gg/gungame/Ambient_Ocean64a.mp3");
         var _loc2_:SoundLoaderContext = new SoundLoaderContext(8000,true);
         this.ambientTrack = new Sound();
         this.ambientTrack.load(_loc1_,_loc2_);
         this.ambientChannel = this.ambientTrack.play(0,0);
         if(this.ambientChannel)
         {
            this.ambientChannel.soundTransform = this.musicTransform;
            this.ambientChannel.addEventListener(Event.SOUND_COMPLETE,this.onAmbientTrackComplete);
         }
      }
      
      private function onAmbientTrackComplete(param1:Event) : *
      {
         this.ambientChannel.removeEventListener(Event.SOUND_COMPLETE,this.onAmbientTrackComplete);
         this.ambientReplayTimeout = setTimeout(this.replayAmbientTrack,180000);
      }
      
      private function replayAmbientTrack() : *
      {
         this.ambientChannel = this.ambientTrack.play();
         this.musicTransform.volume = Settings.ambientMusicLevel;
         this.ambientChannel.soundTransform = this.musicTransform;
         this.ambientChannel.addEventListener(Event.SOUND_COMPLETE,this.onAmbientTrackComplete);
      }
      
      public function playElectronicTrack() : *
      {
         var _loc1_:URLRequest = new URLRequest("http://www.multiplayer.gg/gungame/meditari80a.mp3");
         var _loc2_:SoundLoaderContext = new SoundLoaderContext(8000,true);
         this.electronicTrack = new Sound();
         this.electronicTrack.load(_loc1_,_loc2_);
         this.electronicChannel = this.electronicTrack.play(0,9999999);
         if(this.electronicChannel)
         {
            this.electronicChannel.soundTransform = this.musicTransform;
         }
      }
      
      public function playSadTrack() : *
      {
         var _loc1_:URLRequest = new URLRequest("http://www.multiplayer.gg/gungame/ominous_piano_atmosphere80a.mp3");
         var _loc2_:SoundLoaderContext = new SoundLoaderContext(8000,true);
         this.sadTrack = new Sound();
         this.sadTrack.load(_loc1_,_loc2_);
         this.sadChannel = this.sadTrack.play();
         if(this.sadChannel)
         {
            this.sadChannel.soundTransform = this.musicTransform;
         }
      }
      
      public function fadeIn() : *
      {
         Tweener.addTween(this.musicTransform,{
            "volume":Settings.ambientMusicLevel,
            "time":2,
            "transition":"linear",
            "onUpdate":this.applyMusicTransform
         });
      }
      
      public function fadeOut(param1:Function = null) : *
      {
         if(Boolean(param1))
         {
            Tweener.addTween(this.musicTransform,{
               "volume":0,
               "time":2,
               "transition":"linear",
               "onUpdate":this.applyMusicTransform,
               "onComplete":param1
            });
         }
         else
         {
            Tweener.addTween(this.musicTransform,{
               "volume":0,
               "time":2,
               "transition":"linear",
               "onUpdate":this.applyMusicTransform,
               "onComplete":param1
            });
         }
      }
      
      private function applyMusicTransform() : *
      {
         if(this.ambientChannel)
         {
            this.ambientChannel.soundTransform = this.musicTransform;
         }
         if(this.electronicChannel)
         {
            this.electronicChannel.soundTransform = this.musicTransform;
         }
         if(this.sadChannel)
         {
            this.sadChannel.soundTransform = this.musicTransform;
         }
      }
      
      public function changeToElectronic() : *
      {
         var fadeComplete:Function = null;
         fadeComplete = function():*
         {
            if(electronicChannel)
            {
               electronicChannel.stop();
            }
            if(ambientChannel)
            {
               ambientChannel.stop();
            }
            if(sadChannel)
            {
               sadChannel.stop();
            }
            playElectronicTrack();
            fadeIn();
         };
         clearTimeout(this.ambientReplayTimeout);
         this.fadeOut(fadeComplete);
      }
      
      public function changeToPiano() : *
      {
         var fadeComplete:Function = null;
         fadeComplete = function():*
         {
            if(electronicChannel)
            {
               electronicChannel.stop();
            }
            if(ambientChannel)
            {
               ambientChannel.stop();
            }
            if(sadChannel)
            {
               sadChannel.stop();
            }
            playAmbientTrack();
            fadeIn();
         };
         this.fadeOut(fadeComplete);
      }
      
      public function changeToSad() : *
      {
         var fadeComplete:Function = null;
         fadeComplete = function():*
         {
            if(electronicChannel)
            {
               electronicChannel.stop();
            }
            if(ambientChannel)
            {
               ambientChannel.stop();
            }
            if(sadChannel)
            {
               sadChannel.stop();
            }
            playSadTrack();
            fadeIn();
         };
         clearTimeout(this.ambientReplayTimeout);
         this.fadeOut(fadeComplete);
      }
      
      public function setMusicVolume(param1:Number) : *
      {
         if(this.musicTransform.volume == Settings.ambientMusicLevel)
         {
            this.musicTransform.volume = param1;
            this.applyMusicTransform();
         }
      }
   }
}

