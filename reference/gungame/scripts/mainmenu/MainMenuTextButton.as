// Readable reference copy - original obfuscated name: §_-bS§.§_-Ky§
package mainmenu
{
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1271")]
   public class MainMenuTextButton extends MovieClip
   {
      
      public var backgroundClip:MovieClip;
      
      public var button:MenuButton;
      
      public var label:TextField;
      
      public var highlightClip:MovieClip;
      
      public function MainMenuTextButton(param1:String)
      {
         super();
         this.label.text = param1;
         this.highlightClip.visible = false;
         this.button.addEventListener(MouseEvent.ROLL_OVER,this.onRollOverOrOut);
         this.button.addEventListener(MouseEvent.ROLL_OUT,this.onRollOverOrOut);
         this.button.addEventListener(MouseEvent.MOUSE_DOWN,this.handleMouseDown);
         this.button.addEventListener(MouseEvent.MOUSE_UP,this.handleMouseUp);
         this.button.addEventListener(MouseEvent.CLICK,this.handleClick);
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
      
      public function updateText(param1:String) : *
      {
         this.label.text = param1;
      }
      
      private function handleMouseUp(param1:MouseEvent) : *
      {
         this.returnToNormal();
      }
      
      private function handleMouseDown(param1:MouseEvent) : *
      {
         this.highlightClip.visible = true;
         this.label.x = 20;
         this.label.y = 12.5;
         this.highlightClip.x = 18;
         this.highlightClip.y = 11.5;
         this.backgroundClip.x = 18;
         this.backgroundClip.y = 9;
      }
      
      private function returnToNormal() : *
      {
         this.highlightClip.visible = false;
         this.label.x = 21;
         this.label.y = 11.5;
         this.highlightClip.x = 19;
         this.highlightClip.y = 10.5;
         this.backgroundClip.x = 19;
         this.backgroundClip.y = 8;
      }
   }
}

