// Readable reference copy - original obfuscated name: §_-R8§.§_-To§
package emblems
{
   import flash.events.Event;
   
   public class EmblemEditorEvent extends Event
   {
      
      public static const EMBLEM_SAVE:String = "emblemSave";
      
      public static const EMBLEM_DISCARD:String = "emblemDiscard";
      
      public var emblemData:EmblemData;
      
      public function EmblemEditorEvent(param1:String, param2:EmblemData = null, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.emblemData = param2;
      }
      
      override public function clone() : Event
      {
         return new EmblemEditorEvent(type,this.emblemData,bubbles,cancelable);
      }
   }
}

