// Readable reference copy - original obfuscated name: §_-bS§.§_-Bg§
package mainmenu
{
   import fl.motion.AdjustColor;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1258")]
   public class MainMenuButton extends MovieClip
   {
      
      public var backgroundClip:MovieClip;
      
      public var button:MenuButton;
      
      public var label:TextField;
      
      public var highlightClip:MovieClip;
      
      private var hueAdjuster:AdjustColor = new AdjustColor();
      
      private var hueFilter:ColorMatrixFilter;
      
      private var hueMatrix:Array = [];
      
      public function MainMenuButton(param1:String, param2:Number = 0)
      {
         super();
         this.label.text = param1;
         this.highlightClip.visible = false;
         this.button.addEventListener(MouseEvent.ROLL_OVER,this.onRollOverOrOut);
         this.button.addEventListener(MouseEvent.ROLL_OUT,this.onRollOverOrOut);
         this.button.addEventListener(MouseEvent.MOUSE_DOWN,this.handleMouseDown);
         this.button.addEventListener(MouseEvent.MOUSE_UP,this.handleMouseUp);
         this.button.addEventListener(MouseEvent.CLICK,this.handleClick);
         this.adjustHue(param2);
      }
      
      private function adjustHue(param1:Number) : *
      {
         this.hueAdjuster.hue = param1;
         this.hueAdjuster.saturation = 0;
         this.hueAdjuster.brightness = -4;
         this.hueAdjuster.contrast = 0;
         this.hueMatrix = this.hueAdjuster.CalculateFinalFlatArray();
         this.hueFilter = new ColorMatrixFilter(this.hueMatrix);
         this.backgroundClip.filters = [this.hueFilter];
      }
      
      private function onRollOverOrOut(param1:MouseEvent) : *
      {
         if(param1.type == MouseEvent.ROLL_OUT)
         {
            this.returnToNormal();
         }
         else
         {
            this.highlightClip.visible = true;
            SoundManager.playSound(menumouseover1);
         }
      }
      
      private function handleClick(param1:MouseEvent) : *
      {
         SoundManager.playSound(click1);
      }
      
      private function handleMouseUp(param1:MouseEvent) : *
      {
         this.returnToNormal();
      }
      
      private function handleMouseDown(param1:MouseEvent) : *
      {
         this.highlightClip.visible = true;
         this.label.x = 35.75;
         this.label.y = 10.4;
         this.highlightClip.x = 12;
         this.highlightClip.y = 9;
         this.backgroundClip.x = 9;
         this.backgroundClip.y = 7;
      }
      
      private function returnToNormal() : *
      {
         this.highlightClip.visible = false;
         this.label.x = 36.75;
         this.label.y = 9.4;
         this.highlightClip.x = 13;
         this.highlightClip.y = 8;
         this.backgroundClip.x = 10;
         this.backgroundClip.y = 6;
      }
   }
}

