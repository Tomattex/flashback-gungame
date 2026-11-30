// Readable reference copy - original obfuscated name: §_-LQ§
package
{
   import events.CheckboxEvent;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol885")]
   public class ToggleCheckbox extends MovieClip
   {
      
      public var button:MenuButton;
      
      private var isToggleOn:Boolean = false;
      
      public function ToggleCheckbox(param1:Boolean = false)
      {
         super();
         stop();
         this.isToggleOn = param1;
         this.button.addEventListener(MouseEvent.CLICK,this.onToggleButtonClicked);
         this.draw();
      }
      
      public function draw() : *
      {
         if(this.isToggleOn)
         {
            this.gotoAndStop(2);
         }
         else
         {
            this.gotoAndStop(1);
         }
      }
      
      private function onToggleButtonClicked(param1:MouseEvent) : *
      {
         this.isToggleOn = !this.isToggleOn;
         this.draw();
         this.dispatchEvent(new CheckboxEvent(CheckboxEvent.CHANGED,this.isToggleOn));
         SoundManager.playSound(SoundButtonClick);
      }
      
      public function get on() : Boolean
      {
         return this.isToggleOn;
      }
      
      public function set on(param1:Boolean) : *
      {
         this.isToggleOn = param1;
         this.draw();
      }
   }
}

