// Readable reference copy - original obfuscated name: events.§_-gQ§
package events
{
   import flash.events.Event;
   
   public class FlagEvent extends Event
   {
      
      public static const FLAG_TOUCHED:String = "flagTouched";
      
      public static const BASE_TOUCHED:String = "baseTouched";
      
      public var championID:Number;
      
      public var flagTeam:Number;
      
      public var championTeam:Number;
      
      public var championName:String;
      
      public function FlagEvent(param1:String, param2:Number, param3:Number, param4:Number, param5:String, param6:Boolean = true, param7:Boolean = false)
      {
         super(param1,param6,param7);
         this.championID = param2;
         this.flagTeam = param4;
         this.championTeam = param3;
         this.championName = param5;
      }
      
      override public function clone() : Event
      {
         return new FlagEvent(type,this.championID,this.championTeam,this.flagTeam,this.championName,bubbles,cancelable);
      }
   }
}

