// Readable reference copy - original obfuscated name: §_-O9§
package
{
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Point;
   
   public class WindParticleLayer extends Sprite
   {
      
      public static var windSpeedX:Number = 4;
      
      public static var useGravity:Number = 2;
      
      public static var windUnusedFactor:Number = 0.1;
      
      public static var driftX:Number = 0.1;
      
      public static var driftY:Number = 0.4;
      
      public static var windRandomness:Number = 0.5;
      
      public static var windParallaxDivisor:Number = 1.5;
      
      public static var windSpinSpeed:Number = 3;
      
      public static var windWrapMargin:Number = 10;
      
      public static var IN_GAME_WIND_PARTICLE_COUNT:Number = 10;
      
      private var windParticleList:Array;
      
      private var isWindInitialized:Boolean = false;
      
      private var lastWrappedCameraPoint:Point;
      
      private var windCameraDelta:Point;
      
      public function WindParticleLayer()
      {
         super();
      }
      
      public function stepFrame(param1:Event) : *
      {
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         if(Settings.windParticlesEnabled == false)
         {
            this.visible = false;
            return;
         }
         this.visible = true;
         var _loc4_:* = 0;
         while(_loc4_ < this.windParticleList.length)
         {
            this.windParticleList[_loc4_].x += windSpeedX * (1 - windRandomness) + Math.random() * windSpeedX * windRandomness + this.windCameraDelta.x;
            this.windParticleList[_loc4_].y += 2.5 * (1 - windRandomness) + Math.random() * useGravity * windRandomness + this.windCameraDelta.y;
            if(this.windParticleList[_loc4_].x < -windWrapMargin)
            {
               this.windParticleList[_loc4_].x += StageSize.stageWidth + windWrapMargin;
            }
            else if(this.windParticleList[_loc4_].x > StageSize.stageWidth + windWrapMargin)
            {
               this.windParticleList[_loc4_].x -= StageSize.stageWidth + windWrapMargin;
            }
            if(this.windParticleList[_loc4_].y < -windWrapMargin)
            {
               this.windParticleList[_loc4_].y += StageSize.stageHeight + windWrapMargin;
            }
            else if(this.windParticleList[_loc4_].y > StageSize.stageHeight + windWrapMargin)
            {
               this.windParticleList[_loc4_].y -= StageSize.stageHeight + windWrapMargin;
            }
            this.windParticleList[_loc4_].rotation += windSpinSpeed;
            _loc4_++;
         }
         this.windCameraDelta.x = 0;
         this.windCameraDelta.y = 0;
      }
      
      public function initialize(param1:Number) : *
      {
         this.windParticleList = new Array();
         var _loc2_:* = 0;
         while(_loc2_ < param1)
         {
            if(Math.random() < 0.5)
            {
               this.windParticleList[_loc2_] = new WindParticle(new windparticle1());
            }
            else
            {
               this.windParticleList[_loc2_] = new WindParticle(new windparticle2());
            }
            this.windParticleList[_loc2_].x = Math.random() * StageSize.stageWidth;
            this.windParticleList[_loc2_].y = Math.random() * 500;
            this.windParticleList[_loc2_].xVelocity = windSpeedX;
            this.windParticleList[_loc2_].yVelocity = useGravity;
            addChild(this.windParticleList[_loc2_]);
            _loc2_++;
         }
         addEventListener(Event.ENTER_FRAME,this.stepFrame);
         this.lastWrappedCameraPoint = new Point(0,0);
         this.windCameraDelta = new Point(0,0);
         this.isWindInitialized = true;
      }
      
      public function deinitialize() : *
      {
         this.destroy();
         this.isWindInitialized = false;
      }
      
      public function newCameraPosition(param1:Point) : *
      {
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         var _loc4_:Point = null;
         if(this.isWindInitialized)
         {
            _loc2_ = param1.x / windParallaxDivisor;
            _loc3_ = param1.y / windParallaxDivisor;
            if(_loc2_ < 0)
            {
               _loc2_ += (StageSize.stageWidth + windWrapMargin) * Math.ceil(Math.abs(_loc2_ / (StageSize.stageWidth + windWrapMargin)));
            }
            if(_loc3_ < 0)
            {
               _loc3_ += (StageSize.stageHeight + windWrapMargin) * Math.ceil(Math.abs(_loc3_ / (StageSize.stageHeight + windWrapMargin)));
            }
            _loc4_ = new Point();
            _loc4_.x = _loc2_ % (StageSize.stageWidth + windWrapMargin);
            _loc4_.y = _loc3_ % (StageSize.stageHeight + windWrapMargin);
            this.windCameraDelta = new Point();
            this.windCameraDelta = this.lastWrappedCameraPoint.subtract(_loc4_);
            this.lastWrappedCameraPoint.x = _loc4_.x;
            this.lastWrappedCameraPoint.y = _loc4_.y;
         }
      }
      
      public function destroy() : *
      {
         var _loc1_:* = undefined;
         if(this.isWindInitialized)
         {
            _loc1_ = 0;
            while(_loc1_ < this.windParticleList.length)
            {
               removeChild(this.windParticleList[_loc1_]);
               this.windParticleList[_loc1_] = null;
               _loc1_++;
            }
            this.windParticleList = null;
            removeEventListener(Event.ENTER_FRAME,this.stepFrame);
         }
      }
      
      public function toggle(param1:Boolean) : *
      {
         if(!param1)
         {
            removeEventListener(Event.ENTER_FRAME,this.stepFrame);
            this.visible = false;
         }
         else
         {
            addEventListener(Event.ENTER_FRAME,this.stepFrame);
            this.visible = true;
         }
      }
   }
}

