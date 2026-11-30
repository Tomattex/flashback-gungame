// Readable reference copy - original obfuscated name: events.§_-dO§
package events
{
   import flash.events.Event;
   
   public class EnergyEvent extends Event
   {
      
      public static const ENERGY_SECOND_TICK:String = "energySecondTick";
      
      public static const ENERGY_STOCKPILE_CHANGED:String = "energyStockpileChanged";
      
      public static const ENERGY_INCOME_TO_STOCKPILE:String = "energyIncomeToStockpile";
      
      public static const ENERGY_INITIAL_VALUES:String = "energyInitialValues";
      
      public var energyIncome:Number;
      
      public var energyStockpile:Number;
      
      public var seconds:Number;
      
      public var gems:Number;
      
      public function EnergyEvent(param1:String, param2:Number = 0, param3:Number = 0, param4:Number = 0, param5:Number = 0, param6:Boolean = true, param7:Boolean = false)
      {
         super(param1,param6,param7);
         this.energyIncome = param2;
         this.energyStockpile = param3;
         this.seconds = param4;
         this.gems = param5;
      }
      
      override public function clone() : Event
      {
         return new EnergyEvent(type,this.energyIncome,this.energyStockpile,this.seconds,this.gems,bubbles,cancelable);
      }
   }
}

