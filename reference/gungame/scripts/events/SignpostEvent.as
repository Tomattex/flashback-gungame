// Readable reference copy - original obfuscated name: events.§_-X9§
package events
{
   import flash.events.Event;
   import flash.geom.Point;
   
   public class SignpostEvent extends Event
   {
      
      public static const SHOW_SIGNPOST:String = "showSignpost";
      
      public static const HIDE_SIGNPOST:String = "hideSignpost";
      
      public static const START_EDIT:String = "startSignpostEdit";
      
      public static const END_EDIT:String = "endSignpostEdit";
      
      public var signpostPosition:Point;
      
      public var signpostText:String;
      
      public function SignpostEvent(param1:String, param2:Point = null, param3:String = null, param4:Boolean = true, param5:Boolean = false)
      {
         super(param1,param4,param5);
         this.signpostPosition = param2;
         this.signpostText = param3;
      }
      
      override public function clone() : Event
      {
         return new SignpostEvent(type,this.signpostPosition,this.signpostText,bubbles,cancelable);
      }
   }
}

