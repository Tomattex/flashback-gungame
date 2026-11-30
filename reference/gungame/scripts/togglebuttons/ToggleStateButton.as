// Readable reference copy - original obfuscated name: §_-3V§.§_-Xs§
package togglebuttons
{
   import flash.display.Bitmap;
   import flash.display.SimpleButton;
   
   public class ToggleStateButton extends SimpleButton
   {
      
      private var greenUp:Bitmap = new Bitmap(new BitmapGreenButtonUp());
      
      private var greenDown:Bitmap = new Bitmap(new BitmapGreenButtonDown());
      
      private var greenOver:Bitmap = new Bitmap(new BitmapGreenButtonOver());
      
      private var redUp:Bitmap = new Bitmap(new BitmapGreyButtonUp());
      
      private var redDown:Bitmap = new Bitmap(new BitmapGreyButtonDown());
      
      private var redOver:Bitmap = new Bitmap(new BitmapGreyButtonOver());
      
      public function ToggleStateButton(param1:Boolean = true)
      {
         super();
         this.setToggleOn(param1);
         hitTestState = this.greenOver;
      }
      
      public function setToggleOn(param1:Boolean) : *
      {
         if(param1)
         {
            upState = this.greenUp;
            downState = this.greenDown;
            overState = this.greenOver;
         }
         else
         {
            upState = this.redUp;
            downState = this.redDown;
            overState = this.redOver;
         }
      }
   }
}

