// Readable reference copy - original obfuscated name: §_-bS§.§_-k9§
package mainmenu
{
   import flash.display.Bitmap;
   import flash.display.SimpleButton;
   import flash.events.MouseEvent;
   
   public class CloseButton extends SimpleButton
   {
      
      public var unusedIconButton:RoundButtonIcon;
      
      private var isActiveLook:Boolean = true;
      
      private var upBitmap:Bitmap = new Bitmap(new BitmapRoundButtonDown());
      
      private var overBitmap:Bitmap = new Bitmap(new BitmapRoundButtonUp());
      
      private var downBitmap:Bitmap = new Bitmap(new BitmapRoundButtonDisabled());
      
      private var disabledBitmap:Bitmap = new Bitmap(new BitmapRoundButtonOver());
      
      private var centeredIconButton:RoundButtonIcon = new RoundButtonIcon();
      
      public function CloseButton()
      {
         super();
         this.upBitmap.smoothing = true;
         this.overBitmap.smoothing = true;
         this.downBitmap.smoothing = true;
         this.disabledBitmap.smoothing = true;
         this.centeredIconButton.x = this.width / 2;
         this.centeredIconButton.y = this.height / 2;
         this.centeredIconButton.width = this.centeredIconButton.height = this.width;
         this.draw();
         tabEnabled = false;
         addEventListener(MouseEvent.CLICK,this.clicked);
      }
      
      private function clicked(param1:MouseEvent) : *
      {
         SoundManager.playSound(SoundButtonClick);
      }
      
      public function ungrey() : *
      {
         this.isActiveLook = true;
         this.enabled = true;
         this.draw();
      }
      
      public function grey() : *
      {
         this.isActiveLook = false;
         this.enabled = false;
         this.draw();
      }
      
      private function draw() : *
      {
         if(this.isActiveLook)
         {
            upState = this.upBitmap;
            downState = this.downBitmap;
            overState = this.overBitmap;
            hitTestState = this.disabledBitmap;
         }
         else
         {
            upState = this.disabledBitmap;
            downState = this.disabledBitmap;
            overState = this.disabledBitmap;
            hitTestState = this.disabledBitmap;
         }
      }
   }
}

