package flashnet.youtube
{
   import flash.events.Event;

   /** The player's state events carry their state in `data` ("0" = ended). */
   public class StateChangeEvent extends Event
   {
      public var data:*;

      public function StateChangeEvent(type:String, data:*)
      {
         super(type);
         this.data = data;
      }

      override public function clone() : Event
      {
         return new StateChangeEvent(this.type,this.data);
      }
   }
}
