// Readable reference copy - original obfuscated name: §_-CZ§
package
{
   import flash.display.Bitmap;
   import flash.events.MouseEvent;
   
   public class JetpackUnlockDialog extends UnlockItemDialog
   {
      
      private var dialogJetpackClass:Class;
      
      public function JetpackUnlockDialog(param1:Class)
      {
         var _loc3_:Bitmap = null;
         super();
         this.dialogJetpackClass = param1;
         this.updateText();
         if(GunGameMain.localPlayerAccount.playerStats.unlocks[this.dialogJetpackClass.$dbName] == false)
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
         var _loc2_:Array = [param1];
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
         GunGameMain.localPlayerAccount.playerStats.unlocks[this.dialogJetpackClass.$dbName] = true;
         --GunGameMain.localPlayerAccount.playerStats.primaryCurrency;
         GunGameMain.localPlayerAccount.saveAccountToServer();
         var _loc2_:UnlockShopPanel = parent as UnlockShopPanel;
         _loc2_.refreshAfterBuy();
         SoundManager.playSound(SoundItemUnlocked);
         GunGameMain.statTracker.trackItemUnlocked(this.dialogJetpackClass.$dbName);
         parent.removeChild(this);
         this.destroy();
      }
      
      private function updateText() : *
      {
         dialogItemNameText.text = this.dialogJetpackClass.$fullName;
         dialogItemGroupText.text = this.dialogJetpackClass.$group;
         statsTextLeft.text = "Capacity: " + this.dialogJetpackClass.$totalFuel + "\n" + "Thrust: " + this.dialogJetpackClass.$thrust + "m/s";
         statsTextRight.text = "Burn rate: " + String(this.dialogJetpackClass.$consumptionRate * 35) + "/s\n";
         if(this.dialogJetpackClass.$totalFuel != Infinity)
         {
            statsTextRight.appendText("Refuel rate: " + String(this.dialogJetpackClass.$rechargeRate * 35) + "/s");
         }
         else
         {
            statsTextRight.appendText("Refuel rate: --");
         }
         matchCostText.text = "Match Cost: $" + this.dialogJetpackClass.$matchCurrencyCost;
      }
      
      public function destroy() : *
      {
         unlockButton.removeEventListener(MouseEvent.CLICK,this.onUnlockClicked);
         behindbutton.removeEventListener(MouseEvent.CLICK,this.onDialogBackgroundClicked);
         this.dialogJetpackClass = null;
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

