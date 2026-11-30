// Readable reference copy - original obfuscated name: §_-Kn§
package
{
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.utils.getTimer;
   
   public class PhysicsTicker extends Sprite
   {
      
      public static var alpha:Number = 0;
      
      public static var frameCount:Number = 0;
      
      private static var staticDispatcher:EventDispatcher = new EventDispatcher();
      
      private var _currentTime:Number = 0;
      
      private var physicsStepMs:Number = Math.round(1000 / 35);
      
      private var timeAccumulator:Number = 0;
      
      public function PhysicsTicker()
      {
         super();
         this.addEventListener(Event.ENTER_FRAME,this.handleEnterFrame);
      }
      
      public static function addEventListener(param1:String, param2:Function, param3:Boolean = false, param4:int = 0, param5:Boolean = false) : void
      {
         staticDispatcher.addEventListener(param1,param2,param3,param4,param5);
      }
      
      public static function removeEventListener(param1:String, param2:Function, param3:Boolean = false) : void
      {
         staticDispatcher.removeEventListener(param1,param2,param3);
      }
      
      public static function dispatchEvent(param1:Event) : Boolean
      {
         return staticDispatcher.dispatchEvent(param1);
      }
      
      public static function hasEventListener(param1:String) : Boolean
      {
         return staticDispatcher.hasEventListener(param1);
      }
      
      private function handleEnterFrame(param1:Event) : *
      {
         var _loc5_:Number = frameCount + 1;
         frameCount = _loc5_;
         var _loc2_:Number = getTimer();
         var _loc3_:Number = _loc2_ - this._currentTime;
         this._currentTime = _loc2_;
         this.timeAccumulator += _loc3_;
         while(this.timeAccumulator >= this.physicsStepMs)
         {
            this.timeAccumulator -= this.physicsStepMs;
            staticDispatcher.dispatchEvent(new Event("timerFramePhysics"));
         }
         PhysicsTicker.alpha = this.timeAccumulator / this.physicsStepMs;
         staticDispatcher.dispatchEvent(new Event("timerFrameGraphics"));
      }
   }
}

