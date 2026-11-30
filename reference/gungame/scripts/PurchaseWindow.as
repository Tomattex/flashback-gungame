// Readable reference copy - original obfuscated name: §_-YJ§
package
{
   import gskinner_geom.ColorMatrix;
   import boots.*;
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.Event;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.filters.*;
   import flash.media.Sound;
   import flash.text.TextField;
   import flash.utils.getQualifiedClassName;
   import weapons.*;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1006")]
   public class PurchaseWindow extends MovieClip
   {
      
      public var sellButton:MovieClip;
      
      public var jetpacksbutton:MenuButton;
      
      public var itemicon:ItemIconFrame;
      
      public var closeButton:MenuButton;
      
      public var currencyText:TextField;
      
      public var itemNameText:TextField;
      
      public var buyButton:SimpleButton;
      
      public var weaponsbutton:MenuButton;
      
      public var bootsbutton:MenuButton;
      
      public var itemGroupText:TextField;
      
      public var inventory1button:MenuButton;
      
      public var inventory1icon:ItemIconFrame;
      
      public var iteminfo2:TextField;
      
      public var inventory0button:MenuButton;
      
      public var inventory0icon:ItemIconFrame;
      
      public var iteminfo3:TextField;
      
      public var iteminfo1:TextField;
      
      public var buyButtonLabel:TextField;
      
      public var itemPriceText:TextField;
      
      private var itemScrollList:ScrollList;
      
      private var selectedItemClass:Class;
      
      private var selectedInventorySlot:Number;
      
      private var currentCategory:String;
      
      private var selectedListIndex:Number;
      
      public function PurchaseWindow()
      {
         super();
         this.tabChildren = false;
         this.tabEnabled = false;
         this.populateWeaponList();
         this.currentCategory = "weapons";
         this.clearItemInfo();
         this.weaponsbutton.addEventListener(MouseEvent.CLICK,this.onTabClicked);
         this.jetpacksbutton.addEventListener(MouseEvent.CLICK,this.onTabClicked);
         this.bootsbutton.addEventListener(MouseEvent.CLICK,this.onTabClicked);
         this.buyButton.addEventListener(MouseEvent.CLICK,this.onBuyClicked);
         this.closeButton.addEventListener(MouseEvent.CLICK,this.onCloseClicked);
         this.inventory0button.addEventListener(MouseEvent.CLICK,this.onInventorySlotClicked);
         this.inventory1button.addEventListener(MouseEvent.CLICK,this.onInventorySlotClicked);
         this.inventory0button.addEventListener(MouseEvent.DOUBLE_CLICK,this.onInventorySlotDoubleClicked);
         this.inventory1button.addEventListener(MouseEvent.DOUBLE_CLICK,this.onInventorySlotDoubleClicked);
         this.inventory0button.doubleClickEnabled = true;
         this.inventory1button.doubleClickEnabled = true;
         this.sellButton.addEventListener(MouseEvent.CLICK,this.onSellClicked);
         this.sellButton.addEventListener(MouseEvent.ROLL_OVER,this.onSellButtonRollOver);
         this.sellButton.addEventListener(MouseEvent.ROLL_OUT,this.onSellButtonRollOut);
         this.updateInventoryDisplay();
         this.sellButton.buttonMode = true;
         this.sellButton.mouseChildren = false;
         addEventListener(Event.ENTER_FRAME,this.onPurchaseWindowEnterFrame);
         this.buyButtonLabel.mouseEnabled = false;
         addEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
      }
      
      private function onAddedToStage(param1:Event) : *
      {
         removeEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
         stage.addEventListener(KeyboardEvent.KEY_UP,this.onStageKeyUp);
      }
      
      private function onStageKeyUp(param1:KeyboardEvent) : *
      {
         if(param1.keyCode == 66 && stage.focus != GameSession.bottomBar.inputtext)
         {
            this.dispatchEvent(new Event("quitClicked"));
         }
      }
      
      private function onTabClicked(param1:MouseEvent) : *
      {
         this.itemScrollList.destroy();
         removeChild(this.itemScrollList);
         this.itemScrollList = null;
         this.clearItemInfo();
         this.selectedItemClass = null;
         this.itemicon.clearIcon();
         if(param1.target.name == "weaponsbutton")
         {
            this.populateWeaponList();
            this.currentCategory = "weapons";
            this.inventory1button.visible = true;
            this.inventory1icon.visible = true;
         }
         else if(param1.target.name == "jetpacksbutton")
         {
            this.populateJetpackList();
            this.currentCategory = "jetpacks";
            this.inventory1button.visible = false;
            this.inventory1icon.visible = false;
         }
         else if(param1.target.name == "bootsbutton")
         {
            this.populateBootsList();
            this.currentCategory = "boots";
            this.inventory1button.visible = false;
            this.inventory1icon.visible = false;
         }
         this.updateInventoryDisplay();
         var _loc2_:Sound = new click1();
         _loc2_.play();
      }
      
      private function clearItemInfo() : *
      {
         this.itemNameText.text = "";
         this.itemGroupText.text = "";
         this.itemPriceText.text = "";
         this.iteminfo1.text = "";
         this.iteminfo2.text = "";
         this.iteminfo3.text = "";
      }
      
      private function populateWeaponList() : *
      {
         var _loc2_:ShopItemRowClip = null;
         var _loc3_:Boolean = false;
         var _loc4_:ColorMatrix = null;
         this.itemScrollList = new ScrollList(ScrollbarThumbClip,ScrollbarGrabber1,278,268,4);
         addChild(this.itemScrollList);
         this.itemScrollList.x = 14;
         this.itemScrollList.y = 70;
         this.itemScrollList.tabChildren = false;
         this.itemScrollList.tabEnabled = false;
         var _loc1_:* = 0;
         while(_loc1_ < WeaponList.list.length)
         {
            _loc2_ = new ShopItemRowClip();
            _loc3_ = _loc1_ != 0 && GunGameMain.localPlayerAccount.playerStats.unlocks.isUnlocked([WeaponList.list[_loc1_].$dbName]) == false;
            _loc2_.buttonMode = true;
            _loc2_.arrayID = _loc1_;
            _loc2_.itemType = "weapon";
            _loc2_.addEventListener(MouseEvent.CLICK,this.listItemClicked);
            _loc2_.addEventListener(MouseEvent.DOUBLE_CLICK,this.listItemDoubleClicked);
            _loc2_.doubleClickEnabled = true;
            _loc2_.addEventListener(MouseEvent.ROLL_OUT,this.listItemRoll);
            _loc2_.addEventListener(MouseEvent.ROLL_OVER,this.listItemRoll);
            _loc2_.itemNameText.mouseEnabled = false;
            _loc2_.itemPriceText.mouseEnabled = false;
            _loc2_.itemNameText.text = WeaponList.list[_loc1_].$fullName;
            _loc2_.itemGroupText.text = WeaponList.list[_loc1_].$group;
            _loc2_.itemPriceText.text = "$" + WeaponList.list[_loc1_].$matchCurrencyCost;
            _loc2_.itemicon.setIcon(new Bitmap(new WeaponList.list[_loc1_].$icon()),WeaponGroups.GROUP_COLOURS[WeaponList.list[_loc1_].$group],_loc3_);
            _loc2_.mouseChildren = false;
            _loc2_.brightborder.visible = false;
            _loc2_.innerglow.visible = false;
            _loc4_ = new ColorMatrix();
            _loc4_.adjustColor(0,0,-100,0);
            if(_loc1_ != 0 && GunGameMain.localPlayerAccount.playerStats.unlocks.isUnlocked([WeaponList.list[_loc1_].$dbName]) == false)
            {
               _loc2_.filters = [new ColorMatrixFilter(_loc4_)];
               _loc2_.mouseEnabled = true;
               _loc2_.doubleClickEnabled = false;
            }
            this.itemScrollList.addItem(_loc2_);
            _loc1_++;
         }
      }
      
      private function populateJetpackList() : *
      {
         var _loc2_:ShopItemRowClip = null;
         var _loc3_:Boolean = false;
         var _loc4_:ColorMatrix = null;
         this.itemScrollList = new ScrollList(ScrollbarThumbClip,ScrollbarGrabber1,278,268,4);
         addChild(this.itemScrollList);
         this.itemScrollList.x = 14;
         this.itemScrollList.y = 70;
         var _loc1_:* = 0;
         while(_loc1_ < JetpackList.list.length)
         {
            _loc2_ = new ShopItemRowClip();
            _loc3_ = _loc1_ != 0 && GunGameMain.localPlayerAccount.playerStats.unlocks.isUnlocked([JetpackList.list[_loc1_].$dbName]) == false;
            _loc2_.buttonMode = true;
            _loc2_.arrayID = _loc1_;
            _loc2_.itemType = "jetpack";
            _loc2_.addEventListener(MouseEvent.CLICK,this.listItemClicked);
            _loc2_.addEventListener(MouseEvent.DOUBLE_CLICK,this.listItemDoubleClicked);
            _loc2_.doubleClickEnabled = true;
            _loc2_.addEventListener(MouseEvent.ROLL_OUT,this.listItemRoll);
            _loc2_.addEventListener(MouseEvent.ROLL_OVER,this.listItemRoll);
            _loc2_.itemNameText.mouseEnabled = false;
            _loc2_.itemPriceText.mouseEnabled = false;
            _loc2_.itemNameText.text = JetpackList.list[_loc1_].$fullName;
            _loc2_.itemGroupText.text = JetpackList.list[_loc1_].$group;
            _loc2_.itemPriceText.text = "$" + JetpackList.list[_loc1_].$matchCurrencyCost;
            _loc2_.itemicon.setIcon(new Bitmap(new JetpackList.list[_loc1_].$icon()),WeaponGroups.GROUP_COLOURS[JetpackList.list[_loc1_].$group],_loc3_);
            _loc2_.mouseChildren = false;
            _loc2_.brightborder.visible = false;
            _loc2_.innerglow.visible = false;
            _loc4_ = new ColorMatrix();
            _loc4_.adjustColor(0,0,-100,0);
            if(_loc1_ != 0 && GunGameMain.localPlayerAccount.playerStats.unlocks.isUnlocked([JetpackList.list[_loc1_].$dbName]) == false)
            {
               _loc2_.filters = [new ColorMatrixFilter(_loc4_)];
               _loc2_.mouseEnabled = true;
               _loc2_.doubleClickEnabled = false;
            }
            this.itemScrollList.addItem(_loc2_);
            _loc1_++;
         }
      }
      
      private function populateBootsList() : *
      {
         var _loc2_:ShopItemRowClip = null;
         var _loc3_:Boolean = false;
         var _loc4_:ColorMatrix = null;
         this.itemScrollList = new ScrollList(ScrollbarThumbClip,ScrollbarGrabber1,278,268,4);
         addChild(this.itemScrollList);
         this.itemScrollList.x = 14;
         this.itemScrollList.y = 70;
         var _loc1_:* = 0;
         while(_loc1_ < BootsList.list.length)
         {
            _loc2_ = new ShopItemRowClip();
            _loc3_ = GunGameMain.localPlayerAccount.playerStats.unlocks.isUnlocked([BootsList.list[_loc1_].$dbName]) == false;
            _loc2_.buttonMode = true;
            _loc2_.arrayID = _loc1_;
            _loc2_.itemType = "boots";
            _loc2_.addEventListener(MouseEvent.CLICK,this.listItemClicked);
            _loc2_.addEventListener(MouseEvent.DOUBLE_CLICK,this.listItemDoubleClicked);
            _loc2_.doubleClickEnabled = true;
            _loc2_.addEventListener(MouseEvent.ROLL_OUT,this.listItemRoll);
            _loc2_.addEventListener(MouseEvent.ROLL_OVER,this.listItemRoll);
            _loc2_.itemNameText.mouseEnabled = false;
            _loc2_.itemPriceText.mouseEnabled = false;
            _loc2_.itemNameText.text = BootsList.list[_loc1_].$fullName;
            _loc2_.itemGroupText.text = BootsList.list[_loc1_].$group;
            _loc2_.itemPriceText.text = "$" + BootsList.list[_loc1_].$matchCurrencyCost;
            _loc2_.itemicon.setIcon(new Bitmap(new BootsList.list[_loc1_].$icon()),WeaponGroups.GROUP_COLOURS[BootsList.list[_loc1_].$group],_loc3_);
            _loc2_.mouseChildren = false;
            _loc2_.brightborder.visible = false;
            _loc2_.innerglow.visible = false;
            _loc4_ = new ColorMatrix();
            _loc4_.adjustColor(0,0,-100,0);
            if(GunGameMain.localPlayerAccount.playerStats.unlocks.isUnlocked([BootsList.list[_loc1_].$dbName]) == false)
            {
               _loc2_.filters = [new ColorMatrixFilter(_loc4_)];
               _loc2_.mouseEnabled = true;
               _loc2_.doubleClickEnabled = false;
            }
            this.itemScrollList.addItem(_loc2_);
            _loc1_++;
         }
      }
      
      private function listItemClicked(param1:MouseEvent) : *
      {
         var _loc2_:Number = Number(param1.target.arrayID);
         this.selectedListIndex = _loc2_;
         var _loc3_:String = param1.target.itemType;
         if(_loc3_ == "weapon")
         {
            this.showWeaponInfo(WeaponList.list[_loc2_]);
            this.selectedItemClass = WeaponList.list[_loc2_];
         }
         else if(_loc3_ == "jetpack")
         {
            this.showJetpackInfo(JetpackList.list[_loc2_]);
            this.selectedItemClass = JetpackList.list[_loc2_];
         }
         else if(_loc3_ == "boots")
         {
            this.showBootsInfo(BootsList.list[_loc2_]);
            this.selectedItemClass = BootsList.list[_loc2_];
         }
         this.clearItemHighlight();
         param1.target.brightborder.visible = true;
         var _loc4_:Sound = new click1();
         _loc4_.play();
         if(_loc3_ == "jetpack")
         {
            if(_loc2_ != 0 && GunGameMain.localPlayerAccount.playerStats.unlocks.isUnlocked([JetpackList.list[_loc2_].$dbName]) == false)
            {
               this.buyButtonLabel.text = "Use unlock point";
            }
            else
            {
               this.buyButtonLabel.text = "Buy";
            }
         }
         else if(_loc3_ == "weapon")
         {
            if(_loc2_ != 0 && GunGameMain.localPlayerAccount.playerStats.unlocks.isUnlocked([WeaponList.list[_loc2_].$dbName]) == false)
            {
               this.buyButtonLabel.text = "Use unlock point";
            }
            else
            {
               this.buyButtonLabel.text = "Buy";
            }
         }
         else if(_loc3_ == "boots")
         {
            if(GunGameMain.localPlayerAccount.playerStats.unlocks.isUnlocked([BootsList.list[_loc2_].$dbName]) == false)
            {
               this.buyButtonLabel.text = "Use unlock point";
            }
            else
            {
               this.buyButtonLabel.text = "Buy";
            }
         }
      }
      
      private function listItemDoubleClicked(param1:MouseEvent) : *
      {
         this.onBuyClicked(null);
      }
      
      private function listItemRoll(param1:MouseEvent) : *
      {
         if(param1.type == MouseEvent.ROLL_OVER)
         {
            param1.target.innerglow.visible = true;
         }
         else if(param1.type == MouseEvent.ROLL_OUT)
         {
            param1.target.innerglow.visible = false;
         }
      }
      
      private function clearItemHighlight() : *
      {
         var _loc1_:* = 0;
         while(_loc1_ < this.itemScrollList.listItems.length)
         {
            this.itemScrollList.listItems[_loc1_].brightborder.visible = false;
            _loc1_++;
         }
      }
      
      private function showWeaponInfo(param1:Class) : *
      {
         var _loc3_:String = null;
         var _loc2_:String = param1.$automatic == true ? "Auto" : "Semi";
         if(param1.$championHitEffects[0])
         {
            _loc3_ = String(param1.$championHitEffects[0].effectAmount);
            if(param1.$areaHitEffects[0])
            {
               _loc3_ += "+" + param1.$areaHitEffects[0].effectAmount + " AoE";
            }
         }
         else if(param1.$areaHitEffects[0])
         {
            _loc3_ = param1.$areaHitEffects[0].effectAmount + " AoE";
         }
         this.itemNameText.text = param1.$fullName;
         this.itemGroupText.text = param1.$group;
         this.iteminfo1.text = "Damage: " + _loc3_ + "\n" + "Rate of fire: " + String(Math.round(60 / (param1.$fireRateDelay / 1000))) + "rpm\n" + "Mag size: " + param1.$shotsPerMag + "\n" + "Velocity: ";
         if(param1.$fireType == "projectile")
         {
            this.iteminfo1.appendText(param1.$projectileType.$startVelocity + "m/s\n");
         }
         else
         {
            this.iteminfo1.appendText("Infinity " + "m/s\n");
         }
         this.iteminfo1.appendText("Terrain Damage: " + param1.$wallDamage);
         var _loc4_:Number = this.mobilityToWeight(param1.$mobility);
         var _loc5_:String = _loc4_.toFixed(2);
         this.iteminfo2.text = "Accuracy: ±" + String(Math.round(param1.$angleVariance / (Math.PI / 180))) + "°\n" + "Weight: " + _loc5_ + " kg\n" + "Operation: " + _loc2_ + "\n" + "Reload time: " + String(param1.$reloadTime / 1000) + " s\n" + "Kill reward: $" + String(param1.$killReward);
         if(param1.$description)
         {
            this.iteminfo3.text = param1.$description;
         }
         else
         {
            this.iteminfo3.text = "";
         }
         this.itemPriceText.text = "$" + param1.$matchCurrencyCost;
         var _loc6_:Array = [param1];
         this.itemicon.setIcon(new Bitmap(new _loc6_[0].$icon()),WeaponGroups.GROUP_COLOURS[_loc6_[0].$group]);
      }
      
      private function mobilityToWeight(param1:Number) : Number
      {
         if(1 - param1 < 0)
         {
            return 1 + (1 - param1) * 2;
         }
         return 1 + (1 - param1) * 7;
      }
      
      private function showJetpackInfo(param1:Class) : *
      {
         this.itemNameText.text = param1.$fullName;
         this.itemGroupText.text = param1.$group;
         this.iteminfo1.text = "Thrust: " + param1.$thrustDescription + "\n";
         this.iteminfo2.text = "Capacity: " + param1.$totalFuel + "\n";
         if(param1.$totalFuel != Infinity)
         {
            this.iteminfo1.appendText("Refuel rate: " + param1.$refuelRateDescription);
         }
         else
         {
            this.iteminfo1.appendText("Refuel rate: --");
         }
         this.itemPriceText.text = "$" + param1.$matchCurrencyCost;
         var _loc2_:Array = [param1];
         this.itemicon.setIcon(new Bitmap(new _loc2_[0].$icon()),WeaponGroups.GROUP_COLOURS[_loc2_[0].$group]);
      }
      
      private function showBootsInfo(param1:Class) : *
      {
         this.itemNameText.text = param1.$fullName;
         this.itemGroupText.text = param1.$group;
         this.iteminfo1.text = "Speed: +" + String(Math.round((param1.$moveSpeed - 1) * 100)) + "%" + "\n";
         this.iteminfo2.text = param1.$description;
         this.itemPriceText.text = "$" + param1.$matchCurrencyCost;
         var _loc2_:Array = [param1];
         this.itemicon.setIcon(new Bitmap(new _loc2_[0].$icon()),WeaponGroups.GROUP_COLOURS[_loc2_[0].$group]);
      }
      
      public function updateInventoryDisplay() : *
      {
         var _loc1_:Array = null;
         var _loc2_:Class = null;
         var _loc3_:Array = null;
         var _loc4_:Class = null;
         this.currencyText.text = "$" + GameSession.players[GameSession.localPlayerIndex].matchCurrency + " / " + GunGameMain.localPlayerAccount.playerStats.primaryCurrency + " unlock points";
         if(this.currentCategory == "weapons")
         {
            _loc1_ = GameSession.players[GameSession.localPlayerIndex].weaponArray;
            this.inventory0icon.setIcon(new Bitmap(new _loc1_[0].$icon()),WeaponGroups.GROUP_COLOURS[_loc1_[0].$group]);
            this.inventory1icon.setIcon(new Bitmap(new _loc1_[1].$icon()),WeaponGroups.GROUP_COLOURS[_loc1_[1].$group]);
            if(_loc1_[0] != WD_NoWeapon && _loc1_[1] != WD_NoWeapon)
            {
               this.buyButtonLabel.text = "Inventory full";
            }
            else
            {
               this.buyButtonLabel.text = "Buy";
            }
         }
         else if(this.currentCategory == "jetpacks")
         {
            _loc2_ = GameSession.players[GameSession.localPlayerIndex].jetpack;
            _loc3_ = [_loc2_];
            this.inventory0icon.setIcon(new Bitmap(new _loc3_[0].$icon()),WeaponGroups.GROUP_COLOURS[_loc2_.$group]);
            if(_loc2_ != JetpackNone)
            {
               this.buyButtonLabel.text = "Inventory full";
            }
            else
            {
               this.buyButtonLabel.text = "Buy";
            }
         }
         else if(this.currentCategory == "boots")
         {
            _loc4_ = GameSession.players[GameSession.localPlayerIndex].boots;
            _loc3_ = [_loc4_];
            this.inventory0icon.setIcon(new Bitmap(new _loc3_[0].$icon()),WeaponGroups.GROUP_COLOURS[_loc4_.$group]);
            if(_loc4_ != TD_None)
            {
               this.buyButtonLabel.text = "Inventory full";
            }
            else
            {
               this.buyButtonLabel.text = "Buy";
            }
         }
      }
      
      public function onPurchaseWindowEnterFrame(param1:Event) : *
      {
         this.currencyText.text = "$" + GameSession.players[GameSession.localPlayerIndex].matchCurrency + " / " + GunGameMain.localPlayerAccount.playerStats.primaryCurrency + " unlock points";
      }
      
      private function onBuyClicked(param1:MouseEvent) : *
      {
         var _loc2_:Sound = null;
         if(this.selectedItemClass)
         {
            if(GunGameMain.localPlayerAccount.playerStats.unlocks.isUnlocked([this.selectedItemClass.$dbName]) == false)
            {
               if(this.canUnlockItem(this.selectedItemClass))
               {
                  GunGameMain.localPlayerAccount.playerStats.unlocks.addUnlockedItem([this.selectedItemClass.$dbName]);
                  --GunGameMain.localPlayerAccount.playerStats.primaryCurrency;
                  GunGameMain.localPlayerAccount.saveAccountToServer();
                  this.itemScrollList.listItems[this.selectedListIndex].filters = [];
                  if(this.selectedItemClass.$type == "weapon")
                  {
                     this.itemScrollList.listItems[this.selectedListIndex].itemicon.clearIcon();
                     this.itemScrollList.listItems[this.selectedListIndex].itemicon.setIcon(new Bitmap(new WeaponList.list[this.selectedListIndex].$icon()),WeaponGroups.GROUP_COLOURS[WeaponList.list[this.selectedListIndex].$group],false);
                     this.itemScrollList.listItems[this.selectedListIndex].doubleClickEnabled = true;
                     if(GameSession.players[GameSession.localPlayerIndex].weaponArray[0] != WD_NoWeapon && GameSession.players[GameSession.localPlayerIndex].weaponArray[1] != WD_NoWeapon)
                     {
                        this.buyButtonLabel.text = "Inventory full";
                     }
                     else
                     {
                        this.buyButtonLabel.text = "Buy";
                     }
                  }
                  else if(this.selectedItemClass.$type == "jetpack")
                  {
                     this.itemScrollList.listItems[this.selectedListIndex].itemicon.clearIcon();
                     this.itemScrollList.listItems[this.selectedListIndex].itemicon.setIcon(new Bitmap(new JetpackList.list[this.selectedListIndex].$icon()),WeaponGroups.GROUP_COLOURS[JetpackList.list[this.selectedListIndex].$group],false);
                     this.itemScrollList.listItems[this.selectedListIndex].doubleClickEnabled = true;
                     if(GameSession.players[GameSession.localPlayerIndex].jetpack != JetpackNone)
                     {
                        this.buyButtonLabel.text = "Inventory full";
                     }
                     else
                     {
                        this.buyButtonLabel.text = "Buy";
                     }
                  }
                  else if(this.selectedItemClass.$type == "boots")
                  {
                     this.itemScrollList.listItems[this.selectedListIndex].itemicon.clearIcon();
                     this.itemScrollList.listItems[this.selectedListIndex].itemicon.setIcon(new Bitmap(new BootsList.list[this.selectedListIndex].$icon()),WeaponGroups.GROUP_COLOURS[BootsList.list[this.selectedListIndex].$group],false);
                     this.itemScrollList.listItems[this.selectedListIndex].doubleClickEnabled = true;
                     if(GameSession.players[GameSession.localPlayerIndex].boots != TD_None)
                     {
                        this.buyButtonLabel.text = "Inventory full";
                     }
                     else
                     {
                        this.buyButtonLabel.text = "Buy";
                     }
                  }
                  SoundManager.playSound(SoundShopSelectItem);
               }
            }
            else if(this.canBuyItem(this.selectedItemClass))
            {
               if(GameSession.localPlayerIndex == 0)
               {
                  GameSession.applyItemPurchase(GameSession.localPlayerIndex,this.selectedItemClass);
                  GameSession.networkEngine.sendStream.send("recvBuyItemComplete",GameSession.localPlayerIndex,getQualifiedClassName(this.selectedItemClass));
               }
               else
               {
                  GameSession.applyItemPurchase(GameSession.localPlayerIndex,this.selectedItemClass);
                  GameSession.networkEngine.sendStream.send("recvItemBuyRequest",GameSession.localPlayerIndex,getQualifiedClassName(this.selectedItemClass));
               }
               this.updateInventoryDisplay();
               _loc2_ = new SoundShopBuy();
               _loc2_.play();
            }
         }
      }
      
      private function canUnlockItem(param1:Class) : *
      {
         if(GunGameMain.localPlayerAccount.playerStats.primaryCurrency >= 1)
         {
            return true;
         }
         return false;
      }
      
      private function canBuyItem(param1:Class) : Boolean
      {
         if(GameSession.players[GameSession.localPlayerIndex].matchCurrency >= param1.$matchCurrencyCost)
         {
            if(this.currentCategory == "weapons")
            {
               if(GameSession.players[GameSession.localPlayerIndex].weaponArray[0] == WD_NoWeapon || GameSession.players[GameSession.localPlayerIndex].weaponArray[1] == WD_NoWeapon)
               {
                  return true;
               }
               return false;
            }
            if(this.currentCategory == "jetpacks")
            {
               if(GameSession.players[GameSession.localPlayerIndex].jetpack == JetpackNone)
               {
                  return true;
               }
               return false;
            }
            if(this.currentCategory == "boots")
            {
               if(GameSession.players[GameSession.localPlayerIndex].boots == TD_None)
               {
                  return true;
               }
               return false;
            }
            throw new Error("Purchase window error, canBuyItem, should have returned value by now!");
         }
         return false;
      }
      
      private function onInventorySlotClicked(param1:MouseEvent) : *
      {
         var _loc2_:GlowFilter = null;
         if(param1.target.name == "inventory0button")
         {
            this.selectedInventorySlot = 0;
         }
         else
         {
            this.selectedInventorySlot = 1;
         }
         if(this.currentCategory == "weapons" && GameSession.players[GameSession.localPlayerIndex].weaponArray[this.selectedInventorySlot] != WD_NoWeapon || this.currentCategory == "jetpacks" && GameSession.players[GameSession.localPlayerIndex].jetpack != JetpackNone || this.currentCategory == "boots" && GameSession.players[GameSession.localPlayerIndex].boots != TD_None)
         {
            _loc2_ = new GlowFilter();
            _loc2_.color = 16711138;
            var _temp_6:* = _loc2_;
            _loc2_.blurY = 2;
            _temp_6.blurX = 2;
            this.inventory0icon.filters = [];
            this.inventory1icon.filters = [];
            this["inventory" + this.selectedInventorySlot + "icon"].filters = [_loc2_];
            if(this.currentCategory == "weapons")
            {
               this.sellButton.selltext.text = "Sell for $" + String(Math.round(GameSession.players[GameSession.localPlayerIndex].weaponArray[this.selectedInventorySlot].$matchCurrencyCost * GunGameMain.sellRefundRatio));
               this.sellButton.selltext.textColor = 16777215;
               this.showWeaponInfo(GameSession.players[GameSession.localPlayerIndex].weaponArray[this.selectedInventorySlot]);
            }
            else if(this.currentCategory == "jetpacks")
            {
               this.sellButton.selltext.text = "Sell for $" + String(Math.round(GameSession.players[GameSession.localPlayerIndex].jetpack.$matchCurrencyCost * GunGameMain.sellRefundRatio));
               this.sellButton.selltext.textColor = 16777215;
               this.showJetpackInfo(GameSession.players[GameSession.localPlayerIndex].jetpack);
            }
            else if(this.currentCategory == "boots")
            {
               this.sellButton.selltext.text = "Sell for $" + String(Math.round(GameSession.players[GameSession.localPlayerIndex].boots.$matchCurrencyCost * GunGameMain.sellRefundRatio));
               this.sellButton.selltext.textColor = 16777215;
               this.showBootsInfo(GameSession.players[GameSession.localPlayerIndex].boots);
            }
         }
         else
         {
            this.selectedInventorySlot = null;
         }
      }
      
      private function onInventorySlotDoubleClicked(param1:MouseEvent) : *
      {
         this.onSellClicked(param1);
      }
      
      private function onSellButtonRollOver(param1:MouseEvent) : *
      {
         if(this.selectedInventorySlot == 0 || this.selectedInventorySlot == 1)
         {
            this.sellButton.gotoAndStop(2);
         }
      }
      
      private function onSellButtonRollOut(param1:MouseEvent) : *
      {
         if(this.selectedInventorySlot == 0 || this.selectedInventorySlot == 1)
         {
            this.sellButton.gotoAndStop(1);
         }
      }
      
      private function onSellClicked(param1:MouseEvent) : *
      {
         var _loc2_:Class = null;
         var _loc3_:String = null;
         var _loc4_:Sound = null;
         if(this.selectedInventorySlot == 0 || this.selectedInventorySlot == 1)
         {
            if(this.currentCategory == "weapons" && GameSession.players[GameSession.localPlayerIndex].weaponArray[this.selectedInventorySlot] != WD_NoWeapon || this.currentCategory == "jetpacks" && GameSession.players[GameSession.localPlayerIndex].jetpack != JetpackNone || this.currentCategory == "boots" && GameSession.players[GameSession.localPlayerIndex].boots != TD_None)
            {
               if(this.currentCategory == "weapons")
               {
                  _loc2_ = GameSession.players[GameSession.localPlayerIndex].weaponArray[this.selectedInventorySlot];
                  _loc3_ = getQualifiedClassName(_loc2_);
               }
               else if(this.currentCategory == "jetpacks")
               {
                  _loc2_ = GameSession.players[GameSession.localPlayerIndex].jetpack;
                  _loc3_ = getQualifiedClassName(_loc2_);
               }
               else if(this.currentCategory == "boots")
               {
                  _loc2_ = GameSession.players[GameSession.localPlayerIndex].boots;
                  _loc3_ = getQualifiedClassName(_loc2_);
               }
               GameSession.networkEngine.sendStream.send("recvSellItemMatch",GameSession.localPlayerIndex,_loc3_);
               GameSession.applyItemSale(GameSession.localPlayerIndex,_loc3_);
               this.sellButton.selltext.textColor = 10066329;
               this.sellButton.selltext.text = "Sell";
               this.inventory0icon.filters = [];
               this.inventory1icon.filters = [];
               this.selectedInventorySlot = null;
               this.updateInventoryDisplay();
               _loc4_ = new SoundShopSell();
               _loc4_.play();
            }
         }
      }
      
      private function onCloseClicked(param1:MouseEvent) : *
      {
         this.dispatchEvent(new Event("quitClicked"));
      }
      
      public function destroy() : *
      {
         this.itemScrollList.destroy();
         this.selectedItemClass = null;
         this.buyButton.removeEventListener(MouseEvent.CLICK,this.onBuyClicked);
         removeEventListener(Event.ENTER_FRAME,this.onPurchaseWindowEnterFrame);
         stage.removeEventListener(KeyboardEvent.KEY_UP,this.onStageKeyUp);
      }
   }
}

