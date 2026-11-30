// Readable reference copy - original obfuscated name: §_-n§
package
{
   import caurina_transitions.Tweener;
   import flash.display.MovieClip;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1240")]
   public class MoneyRewardPopup extends MovieClip
   {
      
      public var textbox:TextField;
      
      public function MoneyRewardPopup(param1:Number)
      {
         super();
         this.textbox.text = "+$" + String(param1);
         Tweener.addTween(this.textbox,{
            "y":-30,
            "alpha":0.7,
            "time":0.6,
            "transition":"easeoutcubic",
            "onComplete":this.fadeOutMoneyPopup
         });
      }
      
      private function fadeOutMoneyPopup() : *
      {
         Tweener.addTween(this.textbox,{
            "y":0,
            "alpha":0,
            "time":0.6,
            "transition":"easeinquad",
            "onComplete":this.removeMoneyPopup
         });
      }
      
      private function removeMoneyPopup() : *
      {
         try
         {
            this.removeChild(this.textbox);
            this.textbox = null;
            parent.removeChild(this);
         }
         catch(e:Error)
         {
         }
      }
   }
}

