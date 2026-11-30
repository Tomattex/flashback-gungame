// Readable reference copy - original obfuscated name: §_-PW§
package
{
   import events.*;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.media.Sound;
   import flash.media.SoundChannel;
   
   public class SoundManager
   {
      
      public static var isMuted:Boolean = false;
      
      public static var connectingLoopSound:Sound = new SoundConnectingLoop();
      
      public static var connectingLoopChannel:SoundChannel = new SoundChannel();
      
      private var activeSounds:Array;
      
      private var gameWorld:GameWorld;
      
      private var cameraPosition:Point;
      
      private var soundIdCounter:Number;
      
      public function SoundManager(param1:GameWorld)
      {
         super();
         this.gameWorld = param1;
         this.activeSounds = new Array();
         this.cameraPosition = this.gameWorld.gameCamera.cameraViewPosition;
         this.soundIdCounter = 0;
         this.gameWorld.addEventListener(SoundEvent.START_SOUND,this.handleSoundStart,false,0,true);
         this.gameWorld.addEventListener(SoundEvent.STOP_SOUND,this.onStopSound,false,0,true);
         this.gameWorld.addEventListener(SoundEvent.MOVE_SOUND,this.onMoveSound,false,0,true);
      }
      
      public static function playSound(param1:Class, param2:Boolean = false) : *
      {
         var _loc3_:Sound = null;
         if(!SoundManager.isMuted)
         {
            _loc3_ = new param1() as Sound;
            _loc3_.play(0);
         }
      }
      
      public static function startConnectingLoop() : *
      {
         if(!SoundManager.isMuted)
         {
            connectingLoopChannel = connectingLoopSound.play(0,999);
         }
      }
      
      public static function stopConnectingLoop() : *
      {
         if(connectingLoopChannel)
         {
            connectingLoopChannel.stop();
         }
      }
      
      public static function playMenuRollOverSound(param1:MouseEvent = null) : *
      {
         var _loc2_:Sound = null;
         if(!SoundManager.isMuted)
         {
            _loc2_ = new menumouseover1() as Sound;
            _loc2_.play();
         }
      }
      
      public function destroy() : *
      {
         this.gameWorld.removeEventListener(SoundEvent.START_SOUND,this.handleSoundStart);
         this.gameWorld.removeEventListener(SoundEvent.STOP_SOUND,this.onStopSound);
         this.gameWorld.removeEventListener(SoundEvent.MOVE_SOUND,this.onMoveSound);
         this.gameWorld = null;
         this.cameraPosition = null;
         var _loc1_:* = 0;
         while(_loc1_ < this.activeSounds.length)
         {
            this.activeSounds[_loc1_].stopSound();
            this.activeSounds[_loc1_] = null;
            _loc1_++;
         }
         this.activeSounds = null;
      }
      
      private function handleSoundStart(param1:SoundEvent) : *
      {
         var _loc2_:* = undefined;
         if(param1.soundIdentifier)
         {
            _loc2_ = 0;
            while(_loc2_ < this.activeSounds.length)
            {
               if(this.activeSounds[_loc2_].soundIdentifier == param1.soundIdentifier)
               {
                  if(!param1.allowRestartSameId)
                  {
                     return;
                  }
                  if(Boolean(param1.loop) && Boolean(this.activeSounds[_loc2_].loop) && param1.soundClass == this.activeSounds[_loc2_].soundClassReference)
                  {
                     this.activeSounds[_loc2_].setExpiryTime(param1.expiryTime);
                     return;
                  }
                  this.activeSounds[_loc2_].stopSound();
                  this.activeSounds[_loc2_] = null;
                  this.activeSounds.splice(_loc2_,1);
                  break;
               }
               _loc2_++;
            }
         }
         if(!param1.soundIdentifier)
         {
            param1.soundIdentifier = "c" + String(++this.soundIdCounter);
         }
         if(!SoundManager.isMuted)
         {
            this.activeSounds.push(new SoundObject(param1.soundClass,param1.loop,this.cameraPosition,param1.soundIdentifier,param1.soundPosition,param1.expiryTime,param1.soundVolume));
            this.activeSounds[this.activeSounds.length - 1].addEventListener("soundComplete",this.onSoundComplete,false,0,true);
         }
      }
      
      private function onStopSound(param1:SoundEvent) : *
      {
         if(!param1.soundIdentifier)
         {
            throw new Error("Error! In order to stop a sound you must provide a soundIntentifier value");
         }
         var _loc2_:* = 0;
         while(_loc2_ < this.activeSounds.length)
         {
            if(this.activeSounds[_loc2_].soundIdentifier == param1.soundIdentifier)
            {
               this.activeSounds[_loc2_].stopSound();
               this.activeSounds[_loc2_] = null;
               this.activeSounds.splice(_loc2_,1);
               break;
            }
            _loc2_++;
         }
      }
      
      private function onMoveSound(param1:SoundEvent) : *
      {
         if(!param1.soundIdentifier || !param1.soundPosition)
         {
            throw new Error("Error! In order to move a sound you must provide a soundIntentifier value and a soundPosition.");
         }
         var _loc2_:* = 0;
         while(_loc2_ < this.activeSounds.length)
         {
            if(this.activeSounds[_loc2_].soundIdentifier == param1.soundIdentifier)
            {
               this.activeSounds[_loc2_].soundPosition = param1.soundPosition;
               break;
            }
            _loc2_++;
         }
      }
      
      private function onSoundComplete(param1:Event) : *
      {
         var _loc2_:String = param1.target.soundIdentifier;
         var _loc3_:* = 0;
         while(_loc3_ < this.activeSounds.length)
         {
            if(this.activeSounds[_loc3_].soundIdentifier == _loc2_)
            {
               this.activeSounds[_loc3_].destroy();
               this.activeSounds[_loc3_] = null;
               this.activeSounds.splice(_loc3_,1);
               break;
            }
            _loc3_++;
         }
      }
   }
}

