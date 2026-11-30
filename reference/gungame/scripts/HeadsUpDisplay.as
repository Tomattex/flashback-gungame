// Readable reference copy - original obfuscated name: §_-lr§
package
{
   import caurina_transitions.Tweener;
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.display.Shape;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.filters.BitmapFilterQuality;
   import flash.filters.GlowFilter;
   import flash.text.TextField;
   import flash.utils.getTimer;
   import ui.KillNotification;
   import weapons.*;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1541")]
   public class HeadsUpDisplay extends MovieClip
   {
      
      public var fuelText:TextField;
      
      public var fuelBar:MovieClip;
      
      public var boxhighlight0:MovieClip;
      
      public var killNotification:KillNotification;
      
      public var boxhighlight1:MovieClip;
      
      public var health:TextField;
      
      public var ammo0:TextField;
      
      public var ammo1:TextField;
      
      public var boxcooldownmask1:MovieClip;
      
      public var boxcooldownmask0:MovieClip;
      
      public var healthBar:MovieClip;
      
      public var portraitMask:MovieClip;
      
      private var hudChampionId:Number = NaN;
      
      private var _championArray:Array;
      
      private var shownHealth:Number = 100;
      
      private var hudMaxHealth:Number = 100;
      
      private var _currentAmmo0:Number = 30;
      
      private var _currentMaxAmmo0:Number = 30;
      
      private var _currentAmmo1:Number = 30;
      
      private var _currentMaxAmmo1:Number = 30;
      
      private var shownFuel:Number = 100;
      
      private var shownTotalFuel:Number = 100;
      
      private var shownWeaponSlot:Number = 0;
      
      private var shownWeaponName:String = "ammo";
      
      private var shownMatchCurrency:Number = 0;
      
      private var avatarGraphic:ChampionGraphic;
      
      private var _showingWeapons:Array = [WD_NoWeapon,WD_NoWeapon];
      
      private var weaponSlotIcons:Array = new Array(2);
      
      private var reloadPieShapes:Array = new Array(2);
      
      private var shownPlayerLevel:Number;
      
      public function HeadsUpDisplay(param1:Array, param2:Number = -1)
      {
         super();
         this._championArray = param1;
         addEventListener(Event.ENTER_FRAME,this.stepFrame);
         if(param2 != -1)
         {
            this.trackedChampionId = param2;
         }
         this.setBoxHighlight(0);
         this.reloadPieShapes[0] = new Shape();
         this.reloadPieShapes[0].x = 251;
         this.reloadPieShapes[0].y = 438;
         addChild(this.reloadPieShapes[0]);
         this.reloadPieShapes[0].scaleX = -1;
         this.reloadPieShapes[0].mask = this.boxcooldownmask0;
         this.reloadPieShapes[0].alpha = 0.8;
         this.reloadPieShapes[1] = new Shape();
         this.reloadPieShapes[1].x = 344;
         this.reloadPieShapes[1].y = 438;
         addChild(this.reloadPieShapes[1]);
         this.reloadPieShapes[1].scaleX = -1;
         this.reloadPieShapes[1].mask = this.boxcooldownmask1;
         this.reloadPieShapes[1].alpha = 0.8;
         StageSize.addEventListener("stageResized",this.onStageResized);
      }
      
      private function onStageResized(param1:Event) : *
      {
         this.y = StageSize.playAreaHeight - 500;
      }
      
      private function setBoxHighlight(param1:Number) : *
      {
         if(param1 == 0)
         {
            this.boxhighlight0.visible = true;
            this.boxhighlight1.visible = false;
         }
         else
         {
            this.boxhighlight0.visible = false;
            this.boxhighlight1.visible = true;
         }
      }
      
      private function stepFrame(param1:Event) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:* = undefined;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         if(!isNaN(this.hudChampionId) && Boolean(this._championArray[this.hudChampionId]))
         {
            this.visible = true;
            if(this._championArray[this.hudChampionId].health != this.shownHealth || this._championArray[this.hudChampionId].weaponArray[0].ammoRemainingInMag != this._currentAmmo0 || this._championArray[this.hudChampionId].weaponArray[0].shotsPerMag != this._currentMaxAmmo0 || this._championArray[this.hudChampionId].weaponArray[1].ammoRemainingInMag != this._currentAmmo1 || this._championArray[this.hudChampionId].weaponArray[1].shotsPerMag != this._currentMaxAmmo1 || this._championArray[this.hudChampionId].jetpack.fuelRemainingInt != this.shownFuel || this._championArray[this.hudChampionId].jetpack.totalFuel != this.shownTotalFuel || GameSession.players[this.hudChampionId].matchCurrency != this.shownMatchCurrency || this._championArray[this.hudChampionId].weapon.weaponData.$fullName != this.shownWeaponName || this._championArray[this.hudChampionId].weaponSlotActive != this.shownWeaponSlot || GameSession.players[this.hudChampionId].playerStats.level != this.shownPlayerLevel)
            {
               if(this._championArray[this.hudChampionId].health != this.shownHealth)
               {
                  Tweener.addTween(this.healthBar,{
                     "scaleX":this._championArray[this.hudChampionId].health / this.hudMaxHealth,
                     "time":0.2,
                     "transition":"easeInOutSine"
                  });
               }
               this.shownHealth = this._championArray[this.hudChampionId].health;
               this._currentAmmo0 = this._championArray[this.hudChampionId].weaponArray[0].ammoRemainingInMag;
               this._currentMaxAmmo0 = this._championArray[this.hudChampionId].weaponArray[0].shotsPerMag;
               this._currentAmmo1 = this._championArray[this.hudChampionId].weaponArray[1].ammoRemainingInMag;
               this._currentMaxAmmo1 = this._championArray[this.hudChampionId].weaponArray[1].shotsPerMag;
               this.shownFuel = this._championArray[this.hudChampionId].jetpack.fuelRemainingInt;
               this.shownTotalFuel = this._championArray[this.hudChampionId].jetpack.totalFuel;
               this.shownWeaponName = this._championArray[this.hudChampionId].weapon.weaponData.$fullName;
               this.shownMatchCurrency = GameSession.players[this.hudChampionId].matchCurrency;
               this.shownWeaponSlot = this._championArray[this.hudChampionId].weaponSlotActive;
               this.shownPlayerLevel = GameSession.players[this.hudChampionId].playerStats.level;
               this.health.text = String(Math.ceil(this.shownHealth)) + "/" + String(this.hudMaxHealth);
               if(this._currentAmmo0 == Infinity)
               {
                  this.ammo0.text = "∞";
               }
               else if(this._currentMaxAmmo0 == 0)
               {
                  this.ammo0.text = "";
               }
               else
               {
                  this.ammo0.text = String(this._currentAmmo0) + "/" + String(this._currentMaxAmmo0);
               }
               if(this._currentAmmo1 == Infinity)
               {
                  this.ammo1.text = "∞";
               }
               else if(this._currentMaxAmmo1 == 0)
               {
                  this.ammo1.text = "";
               }
               else
               {
                  this.ammo1.text = String(this._currentAmmo1) + "/" + String(this._currentMaxAmmo1);
               }
               if(this.shownFuel == Infinity)
               {
                  this.fuelText.text = "∞";
               }
               else
               {
                  this.fuelText.text = String(this.shownFuel) + "/" + String(this.shownTotalFuel);
               }
               this.fuelBar.scaleX = this.shownFuel / this.shownTotalFuel;
               this.setBoxHighlight(this.shownWeaponSlot);
            }
            _loc2_ = 0;
            while(_loc2_ < 2)
            {
               if(this._showingWeapons[_loc2_] != GameSession.players[this.hudChampionId].weaponArray[_loc2_])
               {
                  this.removeWeaponSlotIcon(_loc2_);
                  this.addWeaponSlotIcon(_loc2_);
               }
               _loc2_++;
            }
            _loc3_ = 0;
            while(_loc3_ < 2)
            {
               if(this._championArray[this.hudChampionId].weaponArray[_loc3_].currentlyReloading)
               {
                  _loc4_ = this._championArray[this.hudChampionId].weaponArray[_loc3_].reloadFinishTime - getTimer();
                  _loc5_ = Number(this._championArray[this.hudChampionId].weaponArray[_loc3_].weaponData.$reloadTime);
                  _loc6_ = _loc4_ / _loc5_;
                  this.reloadPieShapes[_loc3_].graphics.clear();
                  ChazTools.drawSegment(this.reloadPieShapes[_loc3_].graphics,-41,21,50,-90,360 * _loc6_ - 90);
                  this.reloadPieShapes[_loc3_].visible = true;
               }
               else
               {
                  this.reloadPieShapes[_loc3_].visible = false;
               }
               _loc3_++;
            }
         }
         else
         {
            this.visible = false;
         }
      }
      
      private function removeHudPortrait() : *
      {
         if(this.avatarGraphic)
         {
            this.avatarGraphic.destroy();
            removeChild(this.avatarGraphic);
            this.avatarGraphic = null;
         }
      }
      
      private function createHudPortrait() : *
      {
         this.avatarGraphic = new ChampionGraphic(GameSession.players[this.hudChampionId].playerStats.currentSetup);
         addChild(this.avatarGraphic);
         var _temp_1:* = this.avatarGraphic;
         this.avatarGraphic.scaleY = 2;
         _temp_1.scaleX = 2;
         this.avatarGraphic.x = 21;
         this.avatarGraphic.y = 423;
         this.avatarGraphic.mask = this.portraitMask;
      }
      
      public function get trackedChampionId() : Number
      {
         return this.hudChampionId;
      }
      
      public function set trackedChampionId(param1:Number) : *
      {
         this.hudChampionId = param1;
         this.removeHudPortrait();
         this.createHudPortrait();
         this.removeWeaponSlotIcon(0);
         this.removeWeaponSlotIcon(1);
         this.addWeaponSlotIcon(0);
         this.addWeaponSlotIcon(1);
      }
      
      private function removeWeaponSlotIcon(param1:Number) : *
      {
         if(this.weaponSlotIcons[param1])
         {
            removeChild(this.weaponSlotIcons[param1]);
            this.weaponSlotIcons[param1] = null;
         }
      }
      
      private function addWeaponSlotIcon(param1:Number) : *
      {
         if(GameSession.players[this.hudChampionId].weaponArray[param1] != WD_NoWeapon)
         {
            this.weaponSlotIcons[param1] = new Bitmap(new GameSession.players[this.hudChampionId].weaponArray[param1].$icon());
            this.applyGlow(this.weaponSlotIcons[param1],WeaponGroups.GROUP_COLOURS[GameSession.players[this.hudChampionId].weaponArray[param1].$group]);
            addChild(this.weaponSlotIcons[param1]);
            this.weaponSlotIcons[param1].y = 438;
            if(param1 == 0)
            {
               this.weaponSlotIcons[param1].x = 253;
            }
            else
            {
               this.weaponSlotIcons[param1].x = 347;
            }
            setChildIndex(this["boxhighlight" + 0],this.numChildren - 1);
            setChildIndex(this["boxhighlight" + 1],this.numChildren - 1);
            setChildIndex(this.reloadPieShapes[0],this.numChildren - 1);
            setChildIndex(this.reloadPieShapes[1],this.numChildren - 1);
            setChildIndex(this["ammo" + 0],this.numChildren - 1);
            setChildIndex(this["ammo" + 1],this.numChildren - 1);
         }
         this._showingWeapons[param1] = GameSession.players[this.hudChampionId].weaponArray[param1];
      }
      
      public function showKillNotification(param1:String, param2:String) : *
      {
         this.killNotification.showKillNotification(param1,param2);
      }
      
      private function onHudShopClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("shopClicked"));
      }
      
      private function applyGlow(param1:Bitmap, param2:Number) : *
      {
         var _loc3_:GlowFilter = new GlowFilter();
         _loc3_.inner = false;
         _loc3_.color = param2;
         _loc3_.blurX = 3;
         _loc3_.blurY = 3;
         _loc3_.quality = BitmapFilterQuality.LOW;
         _loc3_.strength = 2;
         var _loc4_:GlowFilter = new GlowFilter();
         _loc4_.inner = false;
         _loc4_.color = param2;
         _loc4_.blurX = 11;
         _loc4_.blurY = 11;
         _loc4_.quality = BitmapFilterQuality.MEDIUM;
         _loc4_.strength = 0.9;
         param1.filters = [_loc3_,_loc4_];
      }
      
      public function destroy() : *
      {
         this._championArray = null;
         removeEventListener(Event.ENTER_FRAME,this.stepFrame);
         this.killNotification.destroy();
      }
   }
}

