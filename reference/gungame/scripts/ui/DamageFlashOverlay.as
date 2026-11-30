// Readable reference copy - original obfuscated name: ui.§_-E7§
package ui
{
   import caurina_transitions.Tweener;
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1391")]
   public class DamageFlashOverlay extends MovieClip
   {
      
      public static var maxPulseAlpha:Number = 0.9;
      
      public static var DAMAGE_FOR_MAX_FLASH:Number = 20;
      
      public function DamageFlashOverlay()
      {
         super();
         this.cacheAsBitmap = true;
         this.mouseEnabled = false;
         this.mouseChildren = false;
         this.initDamageFlash();
         this.alpha = 0;
      }
      
      private function initDamageFlash() : *
      {
      }
      
      public function flashForDamage(param1:Number) : *
      {
         this.alpha = this.alphaForDamage(param1);
         Tweener.addTween(this,{
            "alpha":0,
            "time":this.alpha,
            "transition":"linear"
         });
      }
      
      private function alphaForDamage(param1:Number) : Number
      {
         var _loc2_:* = Math.min(DAMAGE_FOR_MAX_FLASH,param1);
         var _loc3_:Number = _loc2_ / DAMAGE_FOR_MAX_FLASH;
         return maxPulseAlpha * _loc3_;
      }
   }
}

