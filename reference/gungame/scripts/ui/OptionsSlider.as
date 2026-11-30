// Readable reference copy - original obfuscated name: ui.§_-6E§
package ui
{
   import events.ValueChangedEvent;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.MouseEvent;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol870")]
   public class OptionsSlider extends MovieClip
   {
      
      public var sliderHandle:SimpleButton;
      
      private var sliderValue:Number;
      
      private var sliderMin:Number;
      
      private var sliderMax:Number;
      
      private var handleDragOffsetX:Number;
      
      private const TRACK_START_X:Number = 3;
      
      private const TRACK_END_X:Number = 124;
      
      public function OptionsSlider()
      {
         super();
         this.sliderHandle.addEventListener(MouseEvent.MOUSE_DOWN,this.onHandleMouseDown);
      }
      
      public function setUp(param1:Number, param2:Number, param3:Number) : *
      {
         this.sliderValue = param1;
         this.sliderMin = param2;
         this.sliderMax = param3;
         this.sliderHandle.x = this.TRACK_START_X + this.sliderValue / this.sliderMax * this.TRACK_END_X;
      }
      
      private function onHandleMouseDown(param1:MouseEvent) : *
      {
         stage.addEventListener(MouseEvent.MOUSE_UP,this.onHandleMouseUp);
         stage.addEventListener(MouseEvent.MOUSE_MOVE,this.onHandleMouseMove);
         this.handleDragOffsetX = param1.localX;
      }
      
      private function onHandleMouseUp(param1:MouseEvent) : *
      {
         stage.removeEventListener(MouseEvent.MOUSE_UP,this.onHandleMouseUp);
         stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.onHandleMouseMove);
      }
      
      private function onHandleMouseMove(param1:MouseEvent) : *
      {
         this.sliderHandle.x = Math.min(Math.max(this.mouseX - this.handleDragOffsetX,this.TRACK_START_X),this.TRACK_END_X);
         var _loc2_:Number = (this.sliderHandle.x - this.TRACK_START_X) / (this.TRACK_END_X - this.TRACK_START_X) * this.sliderMax;
         if(_loc2_ != this.sliderValue)
         {
            this.sliderValue = _loc2_;
            dispatchEvent(new ValueChangedEvent(ValueChangedEvent.CHANGED,this.sliderValue));
            SoundManager.playSound(SoundSliderTick);
         }
      }
   }
}

