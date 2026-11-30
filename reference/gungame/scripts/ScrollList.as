// Readable reference copy - original obfuscated name: §_-ME§
package
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Rectangle;
   
   public class ScrollList extends MovieClip
   {
      
      private var scrollThumb:MovieClip;
      
      private var rowItems:Array;
      
      private var itemContainer:MovieClip;
      
      private var listItemCount:Number;
      
      private var listWidth:Number;
      
      private var listHeight:Number;
      
      private var _gapSizeBetweenItems:Number;
      
      private var thumbDragOffset:Number;
      
      private var thumbGripIcon:MovieClip;
      
      public function ScrollList(param1:Class, param2:Class, param3:Number, param4:Number, param5:Number)
      {
         super();
         this.scrollThumb = new param1();
         addChild(this.scrollThumb);
         this.listWidth = param3;
         this.scrollThumb.x = param3;
         this.scrollThumb.addEventListener(MouseEvent.MOUSE_DOWN,this.onThumbMouseDown);
         this.scrollThumb.scale9Grid = new Rectangle(3.5,24,7,9);
         this.thumbGripIcon = new param2();
         addChild(this.thumbGripIcon);
         this.thumbGripIcon.mouseEnabled = false;
         this.rowItems = new Array();
         this.listHeight = param4;
         this._gapSizeBetweenItems = param5;
         this.itemContainer = new MovieClip();
         addChild(this.itemContainer);
         this.listItemCount = 0;
         this.itemContainer.scrollRect = new Rectangle(0,0,param3,this.listHeight);
      }
      
      private function onThumbMouseDown(param1:MouseEvent) : *
      {
         stage.addEventListener(MouseEvent.MOUSE_UP,this.onThumbMouseUp);
         addEventListener(Event.ENTER_FRAME,this.onThumbDragFrame);
         this.thumbDragOffset = this.mouseY - this.scrollThumb.y;
      }
      
      private function onThumbDragFrame(param1:Event) : *
      {
         var _loc2_:Number = this.mouseY - this.thumbDragOffset;
         var _loc3_:Number = ChazTools.inBetween(0,1,_loc2_ / (this.listHeight - this.scrollThumb.height));
         this.scrollThumb.y = _loc3_ * (this.listHeight - this.scrollThumb.height);
         this.itemContainer.scrollRect = new Rectangle(0,_loc3_ * (this.itemContainer.transform.pixelBounds.height - this.listHeight),this.listWidth,this.listHeight);
         this.thumbGripIcon.x = this.scrollThumb.x + this.scrollThumb.width / 2;
         this.thumbGripIcon.y = this.scrollThumb.y + this.scrollThumb.height / 2;
      }
      
      private function onThumbMouseUp(param1:MouseEvent) : *
      {
         stage.removeEventListener(MouseEvent.MOUSE_UP,this.onThumbMouseUp);
         removeEventListener(Event.ENTER_FRAME,this.onThumbDragFrame);
      }
      
      public function addItem(param1:DisplayObject) : *
      {
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         if(stage)
         {
            _loc2_ = 1;
         }
         else
         {
            _loc2_ = 0.2;
         }
         ++this.listItemCount;
         this.rowItems[this.listItemCount - 1] = param1;
         if(this.listItemCount > 1)
         {
            _loc3_ = this.itemContainer.transform.pixelBounds.height * _loc2_ + this._gapSizeBetweenItems;
         }
         else
         {
            _loc3_ = 0;
         }
         this.itemContainer.addChild(param1);
         param1.y = _loc3_;
         this.scrollThumb.height = this.listHeight / (this.itemContainer.transform.pixelBounds.height * _loc2_) * this.listHeight;
         this.thumbGripIcon.x = this.scrollThumb.x + this.scrollThumb.width / 2;
         this.thumbGripIcon.y = this.scrollThumb.y + this.scrollThumb.height / 2;
         if(this.listHeight > this.itemContainer.transform.pixelBounds.height * _loc2_)
         {
            this.scrollThumb.visible = false;
            this.thumbGripIcon.visible = false;
         }
         else
         {
            this.scrollThumb.visible = true;
            this.thumbGripIcon.visible = true;
         }
      }
      
      public function destroy() : *
      {
         this.scrollThumb.removeEventListener(MouseEvent.MOUSE_DOWN,this.onThumbMouseDown);
         stage.removeEventListener(MouseEvent.MOUSE_UP,this.onThumbMouseUp);
         removeEventListener(Event.ENTER_FRAME,this.onThumbDragFrame);
         var _loc1_:* = 0;
         while(_loc1_ < this.rowItems.length)
         {
            this.itemContainer.removeChild(this.rowItems[_loc1_]);
            this.rowItems[_loc1_] = null;
            _loc1_++;
         }
      }
      
      public function get listItems() : Array
      {
         return this.rowItems;
      }
   }
}

