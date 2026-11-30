// Readable reference copy - original obfuscated name: §_-Ok§.§_-3z§
package editor
{
   import caurina_transitions.Tweener;
   import events.IconEvent;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.Event;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1489")]
   public class EditorBlockPalette extends MovieClip
   {
      
      public var scrollLeftArrow:SimpleButton;
      
      public var sceneryRowMask:MovieClip;
      
      public var descriptionText:TextField;
      
      public var scrollRightArrow:SimpleButton;
      
      private var activeRowIndex:Number = 1;
      
      private var canScrollRow:Boolean = true;
      
      private var _rowArray:Array;
      
      private var rowLeftLimitX:Number = 160;
      
      private var rowRightLimitX:Number = 530;
      
      public function EditorBlockPalette()
      {
         super();
         addEventListener(Event.ENTER_FRAME,this.handleEnterFrame);
         this._rowArray = new Array();
         this._rowArray[0] = new EditorIconRow("block");
         addChild(this._rowArray[0]);
         this._rowArray[0].y = 81;
         this._rowArray[1] = new EditorIconRow("scenery");
         addChild(this._rowArray[1]);
         this._rowArray[1].y = 119;
         this._rowArray[2] = new EditorIconRow("objectives");
         addChild(this._rowArray[2]);
         this._rowArray[2].y = 157;
         this._rowArray[3] = new EditorIconRow("fluids");
         addChild(this._rowArray[3]);
         this._rowArray[3].y = 195;
         this._rowArray[0].x = 160;
         this._rowArray[1].x = 160;
         this._rowArray[2].x = 160;
         this._rowArray[3].x = 160;
         this._rowArray[1].mask = this.sceneryRowMask;
         this._rowArray[0].addEventListener(IconEvent.BEEN_HOVERED,this.onPaletteIconHovered);
         this._rowArray[1].addEventListener(IconEvent.BEEN_HOVERED,this.onPaletteIconHovered);
         this._rowArray[2].addEventListener(IconEvent.BEEN_HOVERED,this.onPaletteIconHovered);
         this._rowArray[3].addEventListener(IconEvent.BEEN_HOVERED,this.onPaletteIconHovered);
         this.sceneryRowMask.mouseEnabled = false;
      }
      
      private function handleEnterFrame(param1:Event) : *
      {
         if(mouseX >= this.scrollLeftArrow.x && mouseX <= this.scrollLeftArrow.x + this.scrollLeftArrow.width && mouseY >= this.scrollLeftArrow.y && mouseY <= this.scrollLeftArrow.y + this.scrollLeftArrow.height && this.canScrollRow)
         {
            this.scrollRowLeft(this.activeRowIndex);
         }
         if(mouseX >= this.scrollRightArrow.x && mouseX <= this.scrollRightArrow.x + this.scrollRightArrow.width && mouseY >= this.scrollRightArrow.y && mouseY <= this.scrollRightArrow.y + this.scrollRightArrow.height && this.canScrollRow)
         {
            this.scrollRowRight(this.activeRowIndex);
         }
      }
      
      private function scrollRowLeft(param1:Number) : *
      {
         var _loc2_:Number = NaN;
         if(this._rowArray[param1].x < this.rowLeftLimitX)
         {
            this.canScrollRow = false;
            _loc2_ = Math.min(this._rowArray[param1].x + 32 + EditorIconRow.iconSpacing,this.rowLeftLimitX);
            Tweener.addTween(this._rowArray[param1],{
               "x":_loc2_,
               "time":0.2,
               "transition":"easeOutQuart",
               "onComplete":this.onRowScrollComplete
            });
            SoundManager.playSound(SoundRollOverTick);
         }
      }
      
      private function scrollRowRight(param1:Number) : *
      {
         var _loc2_:Number = NaN;
         if(this._rowArray[param1].x + this._rowArray[param1].width > this.rowRightLimitX)
         {
            this.canScrollRow = false;
            _loc2_ = this._rowArray[param1].x - (32 + EditorIconRow.iconSpacing);
            Tweener.addTween(this._rowArray[param1],{
               "x":_loc2_,
               "time":0.2,
               "transition":"easeOutQuart",
               "onComplete":this.onRowScrollComplete
            });
            SoundManager.playSound(SoundRollOverTick);
         }
      }
      
      private function onRowScrollComplete() : *
      {
         this.canScrollRow = true;
      }
      
      public function moveArrowsToRow(param1:Number) : *
      {
         Tweener.addTween(this.scrollLeftArrow,{
            "y":82 + 38 * param1,
            "time":0.2,
            "transition":"easeInOutSine"
         });
         Tweener.addTween(this.scrollRightArrow,{
            "y":82 + 38 * param1,
            "time":0.2,
            "transition":"easeInOutSine"
         });
      }
      
      private function onPaletteIconHovered(param1:IconEvent) : *
      {
         this.setDescriptionText(param1.description);
      }
      
      private function setDescriptionText(param1:String) : *
      {
         this.descriptionText.text = param1;
      }
      
      public function destroy() : *
      {
         removeEventListener(Event.ENTER_FRAME,this.handleEnterFrame);
         var _loc1_:* = 0;
         while(_loc1_ < this._rowArray.length)
         {
            Tweener.removeTweens(this._rowArray[_loc1_]);
            _loc1_++;
         }
         Tweener.removeTweens(this.scrollLeftArrow);
         Tweener.removeTweens(this.scrollRightArrow);
         this._rowArray = null;
      }
   }
}

