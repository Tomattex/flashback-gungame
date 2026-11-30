// Readable reference copy - original obfuscated name: events.§_-O2§
package events
{
   import flash.display.BitmapData;
   import flash.events.Event;
   
   public class IconEvent extends Event
   {
      
      public static const BEEN_CLICKED:String = "beenClicked";
      
      public static const BEEN_HOVERED:String = "beenHovered";
      
      public var blockID:Number;
      
      public var blockName:String;
      
      public var description:String;
      
      public var bitmapData:BitmapData;
      
      public function IconEvent(param1:String, param2:Number, param3:String, param4:String = "", param5:* = null, param6:Boolean = false, param7:Boolean = false)
      {
         super(param1,param6,param7);
         this.blockID = param2;
         this.blockName = param3;
         this.description = param4;
         this.bitmapData = param5;
      }
      
      override public function clone() : Event
      {
         return new IconEvent(type,this.blockID,this.blockName,this.description,this.bitmapData,bubbles,cancelable);
      }
   }
}

