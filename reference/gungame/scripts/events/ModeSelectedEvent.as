// Readable reference copy - original obfuscated name: events.§_-So§
package events
{
   import flash.events.Event;
   
   public class ModeSelectedEvent extends Event
   {
      
      public static const MODE_SELECTED:String = "modeSelected";
      
      public var controller:Class;
      
      public var resetItemsEachRound:Boolean;
      
      public var startingMatchCurrency:Number;
      
      public function ModeSelectedEvent(param1:String, param2:Class, param3:Boolean, param4:Number, param5:Boolean = true, param6:Boolean = false)
      {
         super(param1,param5,param6);
         this.controller = param2;
         this.resetItemsEachRound = param3;
         this.startingMatchCurrency = param4;
      }
      
      override public function clone() : Event
      {
         return new ModeSelectedEvent(type,this.controller,this.resetItemsEachRound,this.startingMatchCurrency,bubbles,cancelable);
      }
   }
}

