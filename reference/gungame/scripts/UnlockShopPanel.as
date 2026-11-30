// Readable reference copy - original obfuscated name: §_-HG§
package
{
   import gskinner_geom.ColorMatrix;
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.filters.BitmapFilterQuality;
   import flash.filters.ColorMatrixFilter;
   import flash.filters.GlowFilter;
   import flash.geom.Point;
   import flash.text.TextField;
   import weapons.*;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1248")]
   public class UnlockShopPanel extends MovieClip
   {
      
      public var unlockPointsText:TextField;
      
      public var unlockShopTitleText:TextField;
      
      private var iconGridWidth:Number = 534;
      
      private var _windowStart:Point = new Point(3,70);
      
      private var iconGrid:Sprite;
      
      private var iconCellSize:Point = new Point(77,45);
      
      private var iconSpacingX:Number;
      
      private var iconsPerRow:Number;
      
      private var iconSpacingY:Number = 3;
      
      private var unlockShopCategory:String;
      
      private var unlockItemListClass:Class;
      
      public function UnlockShopPanel(param1:String = "weapons")
      {
         super();
         this.unlockShopCategory = param1;
         if(param1 == "weapons")
         {
            this.unlockItemListClass = WeaponList;
            this.unlockShopTitleText.text = "Weapons";
         }
         else if(param1 == "jetpacks")
         {
            this.unlockItemListClass = JetpackList;
            this.unlockShopTitleText.text = "Jetpacks";
         }
         this.iconsPerRow = Math.floor(this.iconGridWidth / this.iconCellSize.x);
         this.iconSpacingX = (this.iconGridWidth - this.iconsPerRow * this.iconCellSize.x) / (this.iconsPerRow - 1);
         this.buildIconGrid();
         this.updateUnlockPointsText();
      }
      
      private function buildIconGrid() : *
      {
         var _loc4_:Bitmap = null;
         var _loc5_:ColorMatrix = null;
         var _loc6_:Sprite = null;
         var _loc1_:Point = new Point(0,0);
         this.iconGrid = new Sprite();
         addChild(this.iconGrid);
         this.iconGrid.x = this._windowStart.x;
         this.iconGrid.y = this._windowStart.y;
         var _loc2_:Number = 0;
         var _loc3_:Number = Number(this.unlockItemListClass.list.length);
         while(_loc2_ < _loc3_)
         {
            _loc4_ = new Bitmap(new this.unlockItemListClass.list[_loc2_].$icon());
            _loc4_.x = _loc1_.x * (this.iconCellSize.x + this.iconSpacingX);
            _loc4_.y = _loc1_.y * (this.iconCellSize.y + this.iconSpacingY);
            this.applyGlow(WeaponGroups.GROUP_COLOURS[this.unlockItemListClass.list[_loc2_].$group],_loc4_);
            _loc5_ = new ColorMatrix();
            _loc5_.adjustColor(0,0,-100,0);
            if(GunGameMain.localPlayerAccount.playerStats.unlocks[this.unlockItemListClass.list[_loc2_].$dbName] == false)
            {
               _loc4_.filters = [new ColorMatrixFilter(_loc5_)];
            }
            _loc6_ = new Sprite();
            _loc6_.addChild(_loc4_);
            _loc6_.addEventListener(MouseEvent.CLICK,this.onShopItemClicked);
            _loc6_.buttonMode = true;
            _loc6_.name = String(_loc2_);
            this.iconGrid.addChild(_loc6_);
            ++_loc1_.x;
            if(_loc1_.x == this.iconsPerRow)
            {
               _loc1_.x = 0;
               ++_loc1_.y;
            }
            _loc2_++;
         }
      }
      
      private function applyGlow(param1:Number, param2:Bitmap) : *
      {
         var _loc3_:GlowFilter = new GlowFilter();
         _loc3_.inner = false;
         _loc3_.color = param1;
         _loc3_.blurX = 3;
         _loc3_.blurY = 3;
         _loc3_.quality = BitmapFilterQuality.LOW;
         _loc3_.strength = 2;
         var _loc4_:GlowFilter = new GlowFilter();
         _loc4_.inner = false;
         _loc4_.color = param1;
         _loc4_.blurX = 11;
         _loc4_.blurY = 11;
         _loc4_.quality = BitmapFilterQuality.MEDIUM;
         _loc4_.strength = 0.9;
         param2.filters = [_loc3_,_loc4_];
      }
      
      public function refreshAfterBuy() : *
      {
         removeChild(this.iconGrid);
         this.iconGrid = null;
         this.buildIconGrid();
         this.updateUnlockPointsText();
      }
      
      private function updateUnlockPointsText() : *
      {
         this.unlockPointsText.text = "Unlock Points: " + GunGameMain.localPlayerAccount.playerStats.primaryCurrency;
      }
      
      private function onShopItemClicked(param1:MouseEvent) : *
      {
         var _loc2_:UnlockItemDialog = null;
         if(this.unlockShopCategory == "weapons")
         {
            _loc2_ = new WeaponUnlockDialog(this.unlockItemListClass.list[Number(param1.target.name)]);
         }
         else if(this.unlockShopCategory == "jetpacks")
         {
            _loc2_ = new JetpackUnlockDialog(this.unlockItemListClass.list[Number(param1.target.name)]);
         }
         addChild(_loc2_);
         _loc2_.x = -this.x;
         _loc2_.y = -this.y;
         SoundManager.playSound(click1);
      }
   }
}

