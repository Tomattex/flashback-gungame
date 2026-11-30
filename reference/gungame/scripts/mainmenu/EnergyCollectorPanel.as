// Readable reference copy - original obfuscated name: §_-bS§.§_-Rs§
package mainmenu
{
   import clock.*;
   import network.PlayerAccount;
   import events.EnergyEvent;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1293")]
   public class EnergyCollectorPanel extends MovieClip
   {
      
      public var collectorDisplay:MovieClip;
      
      public var button:MenuButton;
      
      public var balanceDisplay:MovieClip;
      
      private var unusedCollectorClock:Clock;
      
      private var unusedIncomeClock:Clock;
      
      private var secondsToNextEnergy:Number;
      
      private var collectorBalance:Number;
      
      private var gemsBalance:Number;
      
      private var energyBalance:Number;
      
      public function EnergyCollectorPanel()
      {
         super();
         this.button.addEventListener(MouseEvent.CLICK,this.onCollectClicked);
         GunGameMain.localPlayerAccount.addEventListener(EnergyEvent.ENERGY_SECOND_TICK,this.onEnergySecondTick);
         GunGameMain.localPlayerAccount.addEventListener(EnergyEvent.ENERGY_INCOME_TO_STOCKPILE,this.onEnergyIncomeToStockpile);
         GunGameMain.localPlayerAccount.addEventListener(EnergyEvent.ENERGY_INITIAL_VALUES,this.onEnergyInitialValues);
      }
      
      private function onEnergyInitialValues(param1:EnergyEvent) : *
      {
         this.secondsToNextEnergy = param1.seconds;
         this.collectorBalance = param1.energyIncome;
         this.gemsBalance = param1.gems;
         this.energyBalance = param1.energyStockpile;
         this.updateCollectorDisplay();
         this.updateBalanceDisplay();
      }
      
      private function onEnergySecondTick(param1:EnergyEvent) : *
      {
         this.secondsToNextEnergy = param1.seconds;
         this.collectorBalance = param1.energyIncome;
         this.updateCollectorDisplay();
      }
      
      private function onEnergyIncomeToStockpile(param1:EnergyEvent) : *
      {
         this.energyBalance = param1.energyStockpile;
         this.collectorBalance = param1.energyIncome;
         this.gemsBalance = param1.gems;
         this.updateCollectorDisplay();
         this.updateBalanceDisplay();
      }
      
      public function initialize() : *
      {
         GunGameMain.localPlayerAccount.addEventListener(EnergyEvent.ENERGY_SECOND_TICK,this.onEnergySecondTick);
      }
      
      public function deinitialize() : *
      {
         GunGameMain.localPlayerAccount.removeEventListener(EnergyEvent.ENERGY_SECOND_TICK,this.onEnergySecondTick);
         GunGameMain.localPlayerAccount.removeEventListener(EnergyEvent.ENERGY_INCOME_TO_STOCKPILE,this.onEnergyIncomeToStockpile);
         GunGameMain.localPlayerAccount.removeEventListener(EnergyEvent.ENERGY_INITIAL_VALUES,this.onEnergyInitialValues);
      }
      
      private function updateCollectorDisplay() : *
      {
         this.collectorDisplay.collectorbalancetext.text = String(this.collectorBalance) + "/" + String(PlayerAccount.maxEnergyIncome);
         if(this.collectorBalance < PlayerAccount.maxEnergyIncome)
         {
            if(this.secondsToNextEnergy > 9)
            {
               this.collectorDisplay.moreintext.text = "more in 0:" + String(this.secondsToNextEnergy);
            }
            else
            {
               this.collectorDisplay.moreintext.text = "more in 0:0" + String(this.secondsToNextEnergy);
            }
         }
         else
         {
            this.collectorDisplay.moreintext.text = "at full capacity!";
         }
         this.collectorDisplay.collectorbar.width = 118 * (this.collectorBalance / PlayerAccount.maxEnergyIncome);
      }
      
      private function updateBalanceDisplay() : *
      {
         this.balanceDisplay.energytext.text = ChazTools.numberToCommaString(this.energyBalance);
         this.balanceDisplay.gemstext.text = ChazTools.numberToCommaString(this.gemsBalance);
      }
      
      private function onCollectClicked(param1:MouseEvent) : *
      {
         GunGameMain.localPlayerAccount.collectEnergy();
      }
   }
}

