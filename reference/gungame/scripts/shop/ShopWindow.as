// Readable reference copy - original obfuscated name: §_-W3§.§_-OS§
package shop
{
   import caurina_transitions.Tweener;
   import mainmenu.CloseButton;
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import items.*;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol752")]
   public class ShopWindow extends MovieClip
   {
      
      public static var tabFadeTime:Number = 0.25;
      
      public var skintabbutton:MenuButton;
      
      public var scrollbar:SimpleButton;
      
      public var weapontabbutton:MenuButton;
      
      public var appareltabbutton:MenuButton;
      
      public var normalcost:TextField;
      
      public var clanCostText:TextField;
      
      public var appareltabtext:TextField;
      
      public var weaponTabText:TextField;
      
      public var descriptionText:TextField;
      
      public var closeXButton:CloseButton;
      
      public var scrollbartrack:MovieClip;
      
      public var skinTabText:TextField;
      
      public var titleText:TextField;
      
      public var frameOverlay:MovieClip;
      
      public var specialtabtext:TextField;
      
      public var specialtabbutton:MenuButton;
      
      private var itemContainer:Sprite;
      
      private var itemGridMask:Sprite;
      
      private var scrollDragOffsetY:Number;
      
      private var selectedItemIcon:Bitmap;
      
      public function ShopWindow()
      {
         super();
         this.itemContainer = new Sprite();
         this.itemContainer.x = -370;
         this.itemContainer.y = -136;
         addChild(this.itemContainer);
         this.itemGridMask = new Sprite();
         this.itemGridMask.graphics.lineStyle(3,65280);
         this.itemGridMask.graphics.beginFill(255);
         this.itemGridMask.graphics.drawRect(-375,-145,425,374);
         this.itemGridMask.graphics.endFill();
         addChild(this.itemGridMask);
         this.itemContainer.mask = this.itemGridMask;
         setChildIndex(this.frameOverlay,this.numChildren - 1);
         this.scrollbar.addEventListener(MouseEvent.MOUSE_DOWN,this.onScrollbarMouseDown);
         this.showShopCategory("weapon");
         this.dimInactiveTabTexts();
         this.weapontabbutton.addEventListener(MouseEvent.CLICK,this.onTabButtonClicked);
         this.appareltabbutton.addEventListener(MouseEvent.CLICK,this.onTabButtonClicked);
         this.skintabbutton.addEventListener(MouseEvent.CLICK,this.onTabButtonClicked);
         this.specialtabbutton.addEventListener(MouseEvent.CLICK,this.onTabButtonClicked);
         this.frameOverlay.mouseEnabled = false;
         this.tabChildren = false;
         this.tabEnabled = false;
      }
      
      private function onTabButtonClicked(param1:MouseEvent) : *
      {
         this.wipeItems();
         if(this.weaponTabText.alpha == 1)
         {
            Tweener.addTween(this.weaponTabText,{
               "alpha":0.5,
               "time":tabFadeTime,
               "transition":"linear"
            });
         }
         if(this.appareltabtext.alpha == 1)
         {
            Tweener.addTween(this.appareltabtext,{
               "alpha":0.5,
               "time":tabFadeTime,
               "transition":"linear"
            });
         }
         if(this.skinTabText.alpha == 1)
         {
            Tweener.addTween(this.skinTabText,{
               "alpha":0.5,
               "time":tabFadeTime,
               "transition":"linear"
            });
         }
         if(this.specialtabtext.alpha == 1)
         {
            Tweener.addTween(this.specialtabtext,{
               "alpha":0.5,
               "time":tabFadeTime,
               "transition":"linear"
            });
         }
         switch(param1.target.name)
         {
            case "weapontabbutton":
               Tweener.addTween(this.weaponTabText,{
                  "alpha":1,
                  "time":tabFadeTime,
                  "transition":"linear"
               });
               this.showShopCategory("weapon");
               break;
            case "appareltabbutton":
               Tweener.addTween(this.appareltabtext,{
                  "alpha":1,
                  "time":tabFadeTime,
                  "transition":"linear"
               });
               this.showShopCategory("apparel");
               break;
            case "skintabbutton":
               Tweener.addTween(this.skinTabText,{
                  "alpha":1,
                  "time":tabFadeTime,
                  "transition":"linear"
               });
               this.showShopCategory("skin");
               break;
            case "specialtabbutton":
               Tweener.addTween(this.specialtabtext,{
                  "alpha":1,
                  "time":tabFadeTime,
                  "transition":"linear"
               });
               this.showShopCategory("special");
         }
      }
      
      private function dimInactiveTabTexts() : *
      {
         this.appareltabtext.alpha = 0.5;
         this.skinTabText.alpha = 0.5;
         this.specialtabtext.alpha = 0.5;
      }
      
      private function showShopCategory(param1:String) : *
      {
         var _loc3_:String = null;
         var _loc4_:Object = null;
         var _loc2_:Array = new Array();
         for(_loc3_ in UnlockableItems.list)
         {
            if(UnlockableItems.list[_loc3_].shopData.category == param1)
            {
               _loc4_ = new Object();
               _loc4_.id = _loc3_;
               _loc4_.topName = UnlockableItems.list[_loc3_].shopData.nameShort;
               _loc4_.price = UnlockableItems.list[_loc3_].shopData.goldCostNormal;
               _loc4_.bitmapData = UnlockableItems.list[_loc3_].shopData.iconBMD;
               _loc2_.push(_loc4_);
            }
         }
         _loc2_.sortOn("price",Array.NUMERIC);
         this.displayItems(_loc2_);
      }
      
      private function wipeItems() : *
      {
         var _loc3_:ShopItemTile = null;
         var _loc1_:Number = this.itemContainer.numChildren;
         var _loc2_:* = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = this.itemContainer.getChildAt(0) as ShopItemTile;
            _loc3_.removeEventListener("clicked",this.onShopItemClicked);
            this.itemContainer.removeChild(_loc3_);
            _loc2_++;
         }
      }
      
      public function displayItems(param1:Array) : *
      {
         var _loc3_:Boolean = false;
         var _loc4_:ShopItemTile = null;
         var _loc2_:* = 0;
         while(_loc2_ < param1.length)
         {
            _loc3_ = false;
            _loc4_ = new ShopItemTile(param1[_loc2_].id,param1[_loc2_].topName,param1[_loc2_].price,param1[_loc2_].bitmapData,_loc3_);
            this.itemContainer.addChild(_loc4_);
            _loc4_.x = _loc2_ % 2 * 205;
            _loc4_.y = Math.floor(_loc2_ / 2) * 90;
            _loc4_.addEventListener("clicked",this.onShopItemClicked);
            _loc4_.alpha = 0;
            Tweener.addTween(_loc4_,{
               "alpha":1,
               "time":0.3,
               "delay":0.05 * _loc2_,
               "transition":"linear"
            });
            _loc2_++;
         }
         this.resetItemScroll();
      }
      
      private function resetItemScroll() : *
      {
         this.itemContainer.y = -137;
         this.scrollbar.y = -137;
         if(this.itemContainer.height < this.itemGridMask.height)
         {
            this.scrollbar.visible = false;
         }
         else
         {
            this.scrollbar.visible = true;
         }
      }
      
      private function showItemDetails(param1:String) : *
      {
         this.titleText.text = UnlockableItems.list[param1].shopData.nameLong;
         this.normalcost.text = UnlockableItems.list[param1].shopData.goldCostNormal;
         this.clanCostText.text = UnlockableItems.list[param1].shopData.goldCostClan;
         this.descriptionText.htmlText = UnlockableItems.list[param1].shopData.description;
         if(!this.selectedItemIcon)
         {
            this.selectedItemIcon = new Bitmap();
            addChild(this.selectedItemIcon);
         }
         this.selectedItemIcon.bitmapData = UnlockableItems.list[param1].shopData.iconBMD;
         this.selectedItemIcon.x = 235 - this.selectedItemIcon.width / 2;
         this.selectedItemIcon.y = -95 - this.selectedItemIcon.height / 2;
      }
      
      private function onShopItemClicked(param1:Event) : *
      {
         var _loc5_:ShopItemTile = null;
         var _loc2_:ShopItemTile = param1.target as ShopItemTile;
         var _loc3_:String = _loc2_.shopItemID;
         var _loc4_:uint = 0;
         while(_loc4_ < this.itemContainer.numChildren)
         {
            _loc5_ = this.itemContainer.getChildAt(_loc4_) as ShopItemTile;
            _loc5_.removeSelectedHighlight();
            _loc4_++;
         }
         this.showItemDetails(_loc3_);
      }
      
      private function onScrollbarMouseDown(param1:MouseEvent) : *
      {
         stage.addEventListener(MouseEvent.MOUSE_MOVE,this.onScrollbarDrag);
         stage.addEventListener(MouseEvent.MOUSE_UP,this.onScrollbarMouseUp);
         this.scrollDragOffsetY = param1.localY;
      }
      
      private function onScrollbarDrag(param1:MouseEvent) : *
      {
         this.scrollbar.y = this.mouseY - this.scrollDragOffsetY;
         var _loc3_:* = 219 - this.scrollbar.height;
         this.scrollbar.y = Math.max(this.scrollbar.y,-137);
         this.scrollbar.y = Math.min(this.scrollbar.y,_loc3_);
         var _loc4_:* = (this.scrollbar.y - -137) / (_loc3_ - -137);
         this.itemContainer.y = -137 - Math.max(this.itemContainer.height + 11 - this.itemGridMask.height,0) * _loc4_;
      }
      
      private function onScrollbarMouseUp(param1:MouseEvent) : *
      {
         stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.onScrollbarDrag);
         stage.removeEventListener(MouseEvent.MOUSE_UP,this.onScrollbarMouseUp);
      }
   }
}

