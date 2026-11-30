// Readable reference copy - original obfuscated name: §_-W3§.§_-7T§
package shop
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol725")]
   public class ShopItemTile extends MovieClip
   {
      
      public var toptext:TextField;
      
      public var selectedhighlight:MovieClip;
      
      public var pricetext:TextField;
      
      public var button:MenuButton;
      
      public var mouseoverhighlight:MovieClip;
      
      private var tileIconBitmap:Bitmap;
      
      public var shopItemID:String;
      
      public function ShopItemTile(param1:String, param2:String, param3:Number, param4:BitmapData, param5:Boolean)
      {
         var _loc6_:ShopTileOwnedBadge = null;
         super();
         this.tileIconBitmap = new Bitmap(param4);
         addChild(this.tileIconBitmap);
         this.tileIconBitmap.x = 100 - this.tileIconBitmap.width / 2;
         this.tileIconBitmap.y = 50 - this.tileIconBitmap.height / 2;
         this.mouseoverhighlight.visible = false;
         this.selectedhighlight.visible = false;
         this.shopItemID = param1;
         this.toptext.text = param2;
         this.pricetext.text = String(param3);
         if(param5)
         {
            _loc6_ = new ShopTileOwnedBadge();
            _loc6_.x = 174;
            _loc6_.y = 28;
            addChild(_loc6_);
         }
         setChildIndex(this.button,this.numChildren - 1);
         this.button.addEventListener(MouseEvent.CLICK,this.onToggleButtonClicked);
         this.button.addEventListener(MouseEvent.ROLL_OVER,this.onTileRollOverOut);
         this.button.addEventListener(MouseEvent.ROLL_OUT,this.onTileRollOverOut);
      }
      
      private function onTileRollOverOut(param1:MouseEvent) : *
      {
         if(param1.type == MouseEvent.ROLL_OVER)
         {
            this.mouseoverhighlight.visible = true;
            SoundManager.playSound(SoundRollOverTick);
         }
         else
         {
            this.mouseoverhighlight.visible = false;
         }
      }
      
      private function onToggleButtonClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("clicked"));
         this.selectedhighlight.visible = true;
      }
      
      public function removeSelectedHighlight() : *
      {
         this.selectedhighlight.visible = false;
      }
   }
}

