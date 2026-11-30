// Readable reference copy - original obfuscated name: §_-Ok§.IconObject
package editor
{
   import events.IconEvent;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class IconObject extends Sprite
   {
      
      public var bitmapData:BitmapData;
      
      public var blockID:Number;
      
      public var blockName:String;
      
      public var description:String;
      
      private var iconBitmap:Bitmap;
      
      private var hoverOutline:Shape;
      
      public function IconObject(param1:BitmapData, param2:Number, param3:String, param4:String)
      {
         super();
         this.bitmapData = param1;
         this.blockID = param2;
         this.blockName = param3;
         this.description = param4;
         this.iconBitmap = new Bitmap(param1);
         if(this.iconBitmap.height > 32)
         {
            this.iconBitmap.width = 32;
            this.iconBitmap.height = 32;
         }
         addChild(this.iconBitmap);
         this.addEventListener(MouseEvent.CLICK,this.beenClicked);
         this.addEventListener(MouseEvent.ROLL_OVER,this.beenHovered);
         this.addEventListener(MouseEvent.ROLL_OUT,this.beenUnhovered);
         this.hoverOutline = new Shape();
         this.hoverOutline.graphics.lineStyle(1,5862799,1);
         this.hoverOutline.graphics.drawRect(0,0,this.iconBitmap.width,this.iconBitmap.height);
         addChild(this.hoverOutline);
         this.hoverOutline.visible = false;
      }
      
      private function beenUnhovered(param1:MouseEvent) : *
      {
         this.hoverOutline.visible = false;
      }
      
      private function beenHovered(param1:MouseEvent) : *
      {
         dispatchEvent(new IconEvent(IconEvent.BEEN_HOVERED,this.blockID,this.blockName,this.description,this.bitmapData,true));
         this.hoverOutline.visible = true;
         SoundManager.playSound(SoundRollOverTick);
      }
      
      private function beenClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new IconEvent(IconEvent.BEEN_CLICKED,this.blockID,this.blockName,"",this.bitmapData,true));
      }
   }
}

