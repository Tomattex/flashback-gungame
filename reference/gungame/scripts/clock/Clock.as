// Readable reference copy - original obfuscated name: §_-SC§.§_-DY§
package clock
{
   import flash.events.*;
   import flash.utils.Timer;
   import flash.utils.getTimer;
   
   public class Clock extends EventDispatcher
   {
      
      protected var time:Number;
      
      protected var isClockRunning:Boolean = false;
      
      protected var tickDelayMs:int = 1000;
      
      protected var timeStep:Number = 1000;
      
      private var pollTimer:Timer;
      
      private var accumulatedMs:int;
      
      private var lastPollTime:int = 0;
      
      public function Clock()
      {
         super();
         this.init();
      }
      
      public function destroy() : void
      {
         this.pollTimer.removeEventListener(TimerEvent.TIMER,this.onPollTimer);
      }
      
      public function syncToSystemTime() : void
      {
         var _loc1_:* = new Date();
         this.time = _loc1_.valueOf();
      }
      
      public function setRealTimeRate() : void
      {
         this.setTimeStep(1000);
         this.setTickDelay(1000);
      }
      
      public function getValue() : Number
      {
         return this.time;
      }
      
      public function setValue(param1:Number) : void
      {
         var _loc2_:* = undefined;
         if(this.time != param1)
         {
            this.time = param1;
            _loc2_ = new ClockEvent(ClockEvent.CHANGE,this.time);
            dispatchEvent(_loc2_);
         }
      }
      
      public function getTimeStep() : Number
      {
         return this.timeStep;
      }
      
      public function setTimeStep(param1:Number) : void
      {
         this.timeStep = param1;
      }
      
      public function getTickDelay() : int
      {
         return this.tickDelayMs;
      }
      
      public function setTickDelay(param1:int) : void
      {
         this.tickDelayMs = param1;
      }
      
      public function stopClock() : void
      {
         this.isClockRunning = false;
      }
      
      public function startClock() : void
      {
         this.isClockRunning = true;
      }
      
      private function init() : void
      {
         this.accumulatedMs = 0;
         this.lastPollTime = getTimer();
         this.pollTimer = new Timer(50);
         this.pollTimer.addEventListener(TimerEvent.TIMER,this.onPollTimer);
         this.pollTimer.start();
      }
      
      private function onPollTimer(param1:TimerEvent) : void
      {
         var _loc2_:* = getTimer();
         var _loc3_:* = _loc2_ - this.lastPollTime;
         this.accumulatedMs += _loc3_;
         if(this.accumulatedMs > this.tickDelayMs)
         {
            if(this.isClockRunning == true)
            {
               this.setValue(this.time + this.timeStep);
            }
            this.accumulatedMs -= this.tickDelayMs;
         }
         this.lastPollTime = _loc2_;
      }
   }
}

