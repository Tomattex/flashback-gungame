// Readable reference copy - original obfuscated name: §_-Xl§.SpawnHighlight
package levels
{
   import caurina_transitions.Tweener;
   import flash.display.Bitmap;
   import flash.display.BlendMode;
   import flash.display.MovieClip;
   
   public class SpawnHighlight extends MovieClip
   {
      
      public static var maxPulseAlpha:Number = 0.5;
      
      public static var minPulseAlpha:Number = 0;
      
      public static var pulseTime:Number = 0.5;
      
      private var highlightBitmap:Bitmap;
      
      public function SpawnHighlight()
      {
         super();
         this.highlightBitmap = new Bitmap(new gp1_p_0());
         addChild(this.highlightBitmap);
         this.blendMode = BlendMode.ADD;
         this.alpha = minPulseAlpha;
      }
      
      public function showSpawnHighlight(param1:Number, param2:Number) : *
      {
         this.highlightBitmap.x = param1;
         this.highlightBitmap.y = param2;
         this.startPulse();
      }
      
      public function hideSpawnHighlight() : *
      {
         this.stopPulse();
      }
      
      public function startPulse() : *
      {
         this.fadeIn();
      }
      
      private function fadeIn() : *
      {
         Tweener.addTween(this,{
            "alpha":maxPulseAlpha,
            "time":pulseTime,
            "transition":"easeInOutSine",
            "onComplete":this.fadeOut
         });
      }
      
      private function fadeOut() : *
      {
         Tweener.addTween(this,{
            "alpha":minPulseAlpha,
            "time":pulseTime,
            "transition":"easeInOutSine",
            "onComplete":this.fadeIn
         });
      }
      
      public function stopPulse() : *
      {
         Tweener.removeTweens(this);
         this.alpha = 0;
      }
   }
}

