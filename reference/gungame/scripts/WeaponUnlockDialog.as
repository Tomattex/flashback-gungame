// Readable reference copy - original obfuscated name: §_-fX§
package
{
   import flash.display.Bitmap;
   import flash.events.MouseEvent;
   
   public class WeaponUnlockDialog extends UnlockItemDialog
   {
      
      private var dialogWeaponClass:Class;
      
      public function WeaponUnlockDialog(param1:Class)
      {
         var _loc3_:Bitmap = null;
         super();
         this.dialogWeaponClass = param1;
         this.updateText();
         if(GunGameMain.localPlayerAccount.playerStats.unlocks[this.dialogWeaponClass.$dbName] == false)
         {
            if(GunGameMain.localPlayerAccount.playerStats.primaryCurrency >= 1)
            {
               unlockButton.addEventListener(MouseEvent.CLICK,this.onUnlockClicked);
               unlockStatusText.visible = false;
            }
            else
            {
               unlockButton.visible = false;
               unlockStatusText.visible = true;
            }
         }
         else
         {
            unlockButton.visible = false;
            unlockStatusText.visible = true;
            unlockStatusText.text = "Item unlocked!";
         }
         behindbutton.useHandCursor = false;
         behindbutton.addEventListener(MouseEvent.CLICK,this.onDialogBackgroundClicked);
         var _loc2_:Array = [this.dialogWeaponClass];
         _loc3_ = new Bitmap(new _loc2_[0].$icon());
         _loc3_.x = 388;
         _loc3_.y = 162;
         addChild(_loc3_);
      }
      
      private function onDialogBackgroundClicked(param1:MouseEvent) : *
      {
         parent.removeChild(this);
         this.destroy();
      }
      
      private function onUnlockClicked(param1:MouseEvent) : *
      {
         GunGameMain.localPlayerAccount.playerStats.unlocks[this.dialogWeaponClass.$dbName] = true;
         --GunGameMain.localPlayerAccount.playerStats.primaryCurrency;
         GunGameMain.localPlayerAccount.saveAccountToServer();
         var _loc2_:UnlockShopPanel = parent as UnlockShopPanel;
         _loc2_.refreshAfterBuy();
         SoundManager.playSound(SoundItemUnlocked);
         GunGameMain.statTracker.trackItemUnlocked(this.dialogWeaponClass.$dbName);
         parent.removeChild(this);
         this.destroy();
      }
      
      private function updateText() : *
      {
         var _loc2_:String = null;
         var _loc1_:String = this.dialogWeaponClass.$automatic == true ? "Auto" : "Semi";
         if(this.dialogWeaponClass.$championHitEffects[0])
         {
            _loc2_ = String(this.dialogWeaponClass.$championHitEffects[0].effectAmount);
            if(this.dialogWeaponClass.$areaHitEffects[0])
            {
               _loc2_ += "+" + this.dialogWeaponClass.$areaHitEffects[0].effectAmount + " AoE";
            }
         }
         else if(this.dialogWeaponClass.$areaHitEffects[0])
         {
            _loc2_ = this.dialogWeaponClass.$areaHitEffects[0].effectAmount + " AoE";
         }
         if(this.dialogWeaponClass.$projectilesPerShot > 1)
         {
            _loc2_ += "x" + String(this.dialogWeaponClass.$projectilesPerShot);
         }
         dialogItemNameText.text = this.dialogWeaponClass.$fullName;
         dialogItemGroupText.text = this.dialogWeaponClass.$group;
         statsTextLeft.text = "Damage: " + _loc2_ + "\n" + "Rate of fire: " + String(Math.round(60 / (this.dialogWeaponClass.$fireRateDelay / 1000))) + "rpm\n" + "Mag size: " + this.dialogWeaponClass.$shotsPerMag + "\n" + "Velocity: ";
         if(this.dialogWeaponClass.$fireType == "projectile")
         {
            statsTextLeft.appendText(this.dialogWeaponClass.$projectileType.$startVelocity + "m/s\n");
         }
         else
         {
            statsTextLeft.appendText("Infinity " + "m/s\n");
         }
         statsTextLeft.appendText("Terrain Damage: " + this.dialogWeaponClass.$wallDamage);
         var _loc3_:Number = this.mobilityToWeight(this.dialogWeaponClass.$mobility);
         var _loc4_:String = _loc3_.toFixed(2);
         statsTextRight.text = "Accuracy: ±" + String(Math.round(this.dialogWeaponClass.$angleVariance / (Math.PI / 180))) + "°\n" + "Weight: " + _loc4_ + " kg\n" + "Operation: " + _loc1_ + "\n" + "Reload time: " + String(this.dialogWeaponClass.$reloadTime / 1000) + " s";
         matchCostText.text = "Match Cost: $" + this.dialogWeaponClass.$matchCurrencyCost;
      }
      
      public function destroy() : *
      {
         unlockButton.removeEventListener(MouseEvent.CLICK,this.onUnlockClicked);
         behindbutton.removeEventListener(MouseEvent.CLICK,this.onDialogBackgroundClicked);
         this.dialogWeaponClass = null;
      }
      
      private function mobilityToWeight(param1:Number) : Number
      {
         if(1 - param1 < 0)
         {
            return 1 + (1 - param1) * 2;
         }
         return 1 + (1 - param1) * 7;
      }
   }
}

