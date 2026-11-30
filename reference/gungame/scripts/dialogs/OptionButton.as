// Readable reference copy - original obfuscated name: §_-bc§.§_-Nn§
package dialogs
{
   import flash.display.Bitmap;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class OptionButton extends SimpleButton
   {
      
      private var upStateSprite:Sprite;
      
      private var overStateSprite:Sprite;
      
      private var downStateSprite:Sprite;
      
      private var upStateLabel:*;
      
      private var overStateLabel:*;
      
      private var downStateLabel:*;
      
      public function OptionButton(param1:String = "green", param2:String = "", param3:Boolean = false)
      {
         super();
         this.upStateSprite = new Sprite();
         this.overStateSprite = new Sprite();
         this.downStateSprite = new Sprite();
         if(param1 == "green")
         {
            if(param3)
            {
               this.upStateSprite.addChild(new Bitmap(new BitmapGreenWideButtonUp()));
               this.overStateSprite.addChild(new Bitmap(new BitmapGreenWideButtonOver()));
               this.downStateSprite.addChild(new Bitmap(new BitmapGreenWideButtonDown()));
            }
            else
            {
               this.upStateSprite.addChild(new Bitmap(new BitmapGreenSmallButtonUp()));
               this.overStateSprite.addChild(new Bitmap(new BitmapGreenSmallButtonOver()));
               this.downStateSprite.addChild(new Bitmap(new BitmapGreenSmallButtonDown()));
            }
            this.upStateLabel = new GreenButtonLabel();
            this.overStateLabel = new GreenButtonLabel();
            this.downStateLabel = new GreenButtonLabel();
         }
         else
         {
            if(param1 != "red")
            {
               throw new Error("OneOptionButton, color " + param1 + " not recognised!");
            }
            if(param3)
            {
               this.upStateSprite.addChild(new Bitmap(new BitmapRedWideButton()));
               this.overStateSprite.addChild(new Bitmap(new BitmapRedWideButton()));
               this.downStateSprite.addChild(new Bitmap(new BitmapRedWideButton()));
            }
            else
            {
               this.upStateSprite.addChild(new Bitmap(new BitmapRedButtonUp()));
               this.overStateSprite.addChild(new Bitmap(new BitmapRedButtonOver()));
               this.downStateSprite.addChild(new Bitmap(new BitmapRedButtonDown()));
            }
            this.upStateLabel = new ButtonLabelClip();
            this.overStateLabel = new ButtonLabelClip();
            this.downStateLabel = new ButtonLabelClip();
         }
         if(param3)
         {
            this.upStateLabel.textfield.width = 140;
            this.overStateLabel.textfield.width = 140;
            this.downStateLabel.textfield.width = 140;
         }
         this.upStateSprite.addChild(this.upStateLabel);
         this.upStateLabel.x = 5;
         this.upStateLabel.y = 6;
         this.upStateLabel.textfield.text = param2;
         this.overStateSprite.addChild(this.overStateLabel);
         this.overStateLabel.x = 5;
         this.overStateLabel.y = 6;
         this.overStateLabel.textfield.text = param2;
         this.downStateSprite.addChild(this.downStateLabel);
         this.downStateLabel.x = 4;
         this.downStateLabel.y = 7;
         this.downStateLabel.textfield.text = param2;
         this.upState = this.upStateSprite;
         this.overState = this.overStateSprite;
         this.downState = this.downStateSprite;
         this.hitTestState = this.upStateSprite;
         this.addEventListener(MouseEvent.CLICK,this.onOptionClickSound);
         this.addEventListener(MouseEvent.ROLL_OVER,this.onOptionRollOverSound);
      }
      
      private function onOptionClickSound(param1:MouseEvent) : *
      {
         SoundManager.playSound(click1);
      }
      
      private function onOptionRollOverSound(param1:MouseEvent) : *
      {
         SoundManager.playSound(menumouseover1);
      }
      
      public function set text(param1:String) : *
      {
         this.upStateLabel.textfield.text = param1;
         this.overStateLabel.textfield.text = param1;
         this.downStateLabel.textfield.text = param1;
      }
   }
}

