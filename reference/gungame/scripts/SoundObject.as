// Readable reference copy - original obfuscated name: SoundObject
package
{
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.TimerEvent;
   import flash.geom.Point;
   import flash.media.Sound;
   import flash.media.SoundChannel;
   import flash.media.SoundTransform;
   import flash.utils.Timer;
   
   public class SoundObject extends EventDispatcher
   {
      
      public static var $maxPanDistance:Number = 700;
      
      public static var $maxVolDistance:Number = 4000;
      
      private var loopSound:Sound;
      
      private var positionalChannel:SoundChannel;
      
      private var positionalTransform:SoundTransform;
      
      private var emitterPosition:Point;
      
      private var cameraPosition:Point;
      
      private var _loop:Boolean;
      
      public var soundIdentifier:String;
      
      public var soundClassReference:Class;
      
      private var expiryTimer:Timer;
      
      private var expiryTimeMs:Number;
      
      private var volumeMultiplier:Number;
      
      public function SoundObject(param1:Class, param2:Boolean, param3:Point, param4:String, param5:* = null, param6:Number = NaN, param7:Number = 1)
      {
         super();
         this.loopSound = new param1();
         this.soundClassReference = param1;
         this.positionalChannel = new SoundChannel();
         this.positionalTransform = new SoundTransform();
         this._loop = param2;
         this.volumeMultiplier = param7;
         if(!this.positionalChannel)
         {
            return;
         }
         if(param2)
         {
            this.positionalChannel = this.loopSound.play(0,9999);
            if(this.positionalChannel == null)
            {
               this.setExpiryTime(100);
               return;
            }
         }
         else
         {
            this.positionalChannel = this.loopSound.play();
            if(this.positionalChannel == null)
            {
               this.setExpiryTime(100);
               return;
            }
            this.positionalChannel.addEventListener(Event.SOUND_COMPLETE,this.onSoundComplete,false,0,true);
         }
         this.positionalChannel.soundTransform = this.positionalTransform;
         this.cameraPosition = param3;
         this.soundIdentifier = param4;
         this.emitterPosition = param5;
         if(!this.emitterPosition)
         {
            this.emitterPosition = this.cameraPosition;
         }
         this.updatePanAndVolume();
         if(!isNaN(param6))
         {
            this.setExpiryTime(param6);
         }
      }
      
      public function setExpiryTime(param1:Number) : *
      {
         if(!isNaN(param1))
         {
            if(this.expiryTimer)
            {
               this.expiryTimer.stop();
               this.expiryTimer = null;
            }
            this.expiryTimeMs = param1;
            this.expiryTimer = new Timer(this.expiryTimeMs);
            this.expiryTimer.addEventListener(TimerEvent.TIMER,this.onSoundComplete);
            this.expiryTimer.start();
         }
      }
      
      private function updatePanAndVolume() : *
      {
         var _loc1_:Point = new Point(this.cameraPosition.x + StageSize.stageWidth / 2,this.cameraPosition.y + StageSize.fullStageHeight / 2);
         var _loc2_:Point = this.emitterPosition.subtract(_loc1_);
         var _loc3_:Number = 1 - Math.min(_loc2_.length / $maxVolDistance,1);
         var _loc4_:Number = _loc2_.x / $maxPanDistance;
         if(_loc4_ < -1)
         {
            _loc4_ = -1;
         }
         else if(_loc4_ > 1)
         {
            _loc4_ = 1;
         }
         this.positionalTransform.pan = _loc4_;
         this.positionalTransform.volume = ChazTools.logarithmicVolume(_loc3_) * this.volumeMultiplier;
         this.positionalChannel.soundTransform = this.positionalTransform;
      }
      
      private function onSoundComplete(param1:Event) : *
      {
         dispatchEvent(new Event("soundComplete"));
      }
      
      public function stopSound() : *
      {
         if(this.positionalChannel)
         {
            this.positionalChannel.stop();
         }
      }
      
      public function set soundPosition(param1:Point) : *
      {
         this.emitterPosition = param1;
         this.updatePanAndVolume();
      }
      
      public function get loop() : Boolean
      {
         return this._loop;
      }
      
      public function destroy() : *
      {
         if(this.positionalChannel)
         {
            this.positionalChannel.stop();
         }
         if(this.expiryTimer)
         {
            this.expiryTimer.stop();
            this.expiryTimer = null;
         }
         this.cameraPosition = null;
         this.positionalChannel = null;
         this.positionalTransform = null;
         this.emitterPosition = null;
         this.loopSound = null;
      }
   }
}

