// Readable reference copy - original obfuscated name: §_-eJ§
package
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   
   public class OneShotSheetAnimation extends Sprite
   {
      
      private var frameBitmap:Bitmap;
      
      private var frameIndex:Number;
      
      private var oneShotSheetBitmap:Bitmap;
      
      public function OneShotSheetAnimation(param1:BitmapData)
      {
         super();
         this.frameBitmap = new Bitmap(new BitmapData(64,64));
         addChild(this.frameBitmap);
         this.frameBitmap.x = -this.frameBitmap.width / 2;
         this.frameBitmap.y = this.frameBitmap.height / 2;
         PhysicsTicker.addEventListener("timerFramePhysics",this.handleEnterFrame);
         this.frameIndex = 0;
         this.oneShotSheetBitmap = new Bitmap(param1);
         this.drawSheetFrame(this.frameBitmap,this.oneShotSheetBitmap,this.frameIndex);
      }
      
      private function handleEnterFrame(param1:Event) : *
      {
         if(this.frameIndex >= this.oneShotSheetBitmap.width / this.frameBitmap.width)
         {
            PhysicsTicker.removeEventListener("timerFramePhysics",this.handleEnterFrame);
            parent.removeChild(this);
         }
         else
         {
            this.drawSheetFrame(this.frameBitmap,this.oneShotSheetBitmap,this.frameIndex);
            ++this.frameIndex;
         }
      }
      
      private function drawSheetFrame(param1:Bitmap, param2:Bitmap, param3:int) : void
      {
         param1.bitmapData.copyPixels(param2.bitmapData,new Rectangle(param3 % 1536 * 64,Math.floor(param3 / 1536) * 64,64,64),new Point(0,0));
      }
   }
}

