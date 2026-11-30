// Readable reference copy - original obfuscated name: §_-Ib§
package
{
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.filters.BitmapFilterQuality;
   import flash.filters.GlowFilter;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol973")]
   public class ItemIconFrame extends MovieClip
   {
      
      public var backgroundClip:MovieClip;
      
      public var iconFrameOverlay:MovieClip;
      
      public var iconMask:MovieClip;
      
      private var iconBitmap:Bitmap;
      
      private var iconHolder:Sprite;
      
      private var lockedOverlayBitmap:Bitmap;
      
      public function ItemIconFrame(param1:Bitmap = null, param2:Number = 8034269)
      {
         super();
         if(param1)
         {
            this.setIcon(param1,param2);
         }
      }
      
      public function setIcon(param1:Bitmap, param2:Number, param3:Boolean = false) : *
      {
         if(this.iconBitmap)
         {
            this.clearIcon();
         }
         this.iconHolder = new Sprite();
         this.iconBitmap = param1;
         this.iconHolder.addChild(this.iconBitmap);
         this.iconHolder.mask = this.iconMask;
         this.iconHolder.x = -this.iconBitmap.width / 2;
         this.iconHolder.y = -this.iconBitmap.height / 2;
         this.applyGlow(param2);
         addChild(this.iconHolder);
         if(param3)
         {
            this.lockedOverlayBitmap = new Bitmap(new IconLockedOverlay());
            this.iconHolder.addChild(this.lockedOverlayBitmap);
         }
         this.setChildIndex(this.backgroundClip,0);
         this.setChildIndex(this.iconHolder,1);
         this.setChildIndex(this.iconFrameOverlay,2);
      }
      
      public function clearIcon() : *
      {
         if(this.iconBitmap)
         {
            this.iconBitmap = null;
         }
         if(this.lockedOverlayBitmap)
         {
            this.iconHolder.removeChild(this.lockedOverlayBitmap);
            this.lockedOverlayBitmap = null;
         }
         if(this.iconHolder)
         {
            removeChild(this.iconHolder);
            this.iconHolder = null;
         }
      }
      
      private function applyGlow(param1:Number) : *
      {
         var _loc2_:GlowFilter = new GlowFilter();
         _loc2_.inner = false;
         _loc2_.color = param1;
         _loc2_.blurX = 3;
         _loc2_.blurY = 3;
         _loc2_.quality = BitmapFilterQuality.LOW;
         _loc2_.strength = 2;
         var _loc3_:GlowFilter = new GlowFilter();
         _loc3_.inner = false;
         _loc3_.color = param1;
         _loc3_.blurX = 11;
         _loc3_.blurY = 11;
         _loc3_.quality = BitmapFilterQuality.MEDIUM;
         _loc3_.strength = 0.9;
         this.iconHolder.filters = [_loc2_,_loc3_];
      }
   }
}

