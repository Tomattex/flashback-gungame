// Readable reference copy - original obfuscated name: §_-iv§
package
{
   import events.FpsEvent;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.filters.BitmapFilterQuality;
   import flash.filters.GlowFilter;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.utils.getTimer;
   
   public class FpsCounter extends Sprite
   {
      
      public static var currentFps:Number = 35;
      
      public static var lagTimeScale:Number = 1;
      
      private static var staticDispatcher:EventDispatcher = new EventDispatcher();
      
      private var fpsLastTime:uint = getTimer();
      
      private var fpsFrameCount:uint = 0;
      
      private var tf:TextField;
      
      private var fpsSampleCount:Number = 0;
      
      private var fpsSampleSum:Number = 0;
      
      private var wasDeactivated:Boolean = false;
      
      private var wasReactivated:Boolean = false;
      
      public function FpsCounter(param1:int = 0, param2:int = 0, param3:uint = 16777215, param4:Boolean = false, param5:uint = 0)
      {
         super();
         x = param1;
         y = param2;
         this.tf = new TextField();
         this.tf.textColor = param3;
         this.tf.text = "----- fps";
         this.tf.selectable = false;
         this.tf.background = param4;
         this.tf.backgroundColor = param5;
         this.tf.autoSize = TextFieldAutoSize.LEFT;
         addChild(this.tf);
         var _loc6_:GlowFilter = new GlowFilter();
         _loc6_.inner = false;
         _loc6_.color = 0;
         _loc6_.blurX = 3;
         _loc6_.blurY = 3;
         _loc6_.quality = BitmapFilterQuality.LOW;
         _loc6_.strength = 255;
         this.tf.filters = [_loc6_];
         width = this.tf.textWidth;
         height = this.tf.textHeight;
         addEventListener(Event.ENTER_FRAME,this.updateFpsCounter);
         addEventListener(Event.DEACTIVATE,this.onAppDeactivate);
         addEventListener(Event.ACTIVATE,this.onAppActivate);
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
      
      public function updateFpsCounter(param1:Event) : void
      {
         var _loc4_:Number = NaN;
         ++this.fpsFrameCount;
         var _loc2_:uint = uint(getTimer());
         var _loc3_:uint = _loc2_ - this.fpsLastTime;
         if(_loc3_ >= 1000)
         {
            _loc4_ = this.fpsFrameCount / _loc3_ * 1000;
            this.tf.text = _loc4_.toFixed(1) + " fps";
            currentFps = _loc4_;
            if(_loc4_ < 33)
            {
               lagTimeScale = Math.min(2,35 / _loc4_);
            }
            else
            {
               lagTimeScale = 1;
            }
            this.fpsFrameCount = 0;
            this.fpsLastTime = _loc2_;
            ++this.fpsSampleCount;
            this.fpsSampleSum += _loc4_;
            staticDispatcher.dispatchEvent(new FpsEvent(FpsEvent.NEW_FPS_VALUE,_loc4_));
            if(this.fpsSampleCount == 10)
            {
               this.fpsSampleCount = 0;
               this.fpsSampleSum /= 10;
               dispatchEvent(new FpsEvent(FpsEvent.SEND_FPS,this.fpsSampleSum));
               if(GunGameMain.isHeadlessMode)
               {
               }
               this.fpsSampleSum = 0;
               if(this.wasReactivated)
               {
                  this.wasDeactivated = false;
                  this.wasReactivated = false;
               }
            }
         }
      }
      
      private function adjustQualityForFps(param1:Number) : *
      {
         if(param1 < 30 && param1 > 4 && this.wasDeactivated == false)
         {
            --Settings.particleDetailLevel;
            if(Settings.particleDetailLevel < 0)
            {
               Settings.particleDetailLevel = 0;
            }
         }
         else if(param1 > 32 && Settings.particleDetailLevel <= 1)
         {
            ++Settings.particleDetailLevel;
         }
         else if(param1 >= 35 && Settings.particleDetailLevel == 2)
         {
         }
      }
      
      private function onAppDeactivate(param1:Event) : *
      {
         this.wasDeactivated = true;
      }
      
      private function onAppActivate(param1:Event) : *
      {
         this.wasReactivated = true;
      }
   }
}

