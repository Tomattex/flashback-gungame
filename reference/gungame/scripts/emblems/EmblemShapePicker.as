// Readable reference copy - original obfuscated name: §_-R8§.§_-mQ§
package emblems
{
   import mainmenu.CloseButton;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.MouseEvent;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1927")]
   public class EmblemShapePicker extends MovieClip
   {
      
      public static var shapePickerColumns:Number = 6;
      
      public var nextbutton:SimpleButton;
      
      public var previousPageButton:SimpleButton;
      
      public var returnbutton:CloseButton;
      
      private var shapePickerPage:Number = 0;
      
      private var shapePickerClips:Array;
      
      private var shapePickerTiles:Array;
      
      public function EmblemShapePicker()
      {
         super();
         this.showShapePage(this.shapePickerPage);
         this.nextbutton.addEventListener(MouseEvent.CLICK,this.onShapePageButtonClicked);
         this.previousPageButton.addEventListener(MouseEvent.CLICK,this.onShapePageButtonClicked);
         this.returnbutton.addEventListener(MouseEvent.CLICK,this.returnClicked);
      }
      
      private function onShapePageButtonClicked(param1:MouseEvent) : *
      {
         SoundManager.playSound(SoundButtonClick);
         if(param1.target.name == "nextbutton")
         {
            this.clearShapePage();
            ++this.shapePickerPage;
            this.showShapePage(this.shapePickerPage);
         }
         else
         {
            this.clearShapePage();
            --this.shapePickerPage;
            if(this.shapePickerPage < 0)
            {
               this.shapePickerPage = 0;
            }
            this.showShapePage(this.shapePickerPage);
         }
      }
      
      private function clearShapePage() : *
      {
         var _loc1_:* = 0;
         while(_loc1_ < this.shapePickerClips.length)
         {
            removeChild(this.shapePickerClips[_loc1_]);
            this.shapePickerClips[_loc1_].removeEventListener(MouseEvent.CLICK,this.onShapeClicked);
            removeChild(this.shapePickerTiles[_loc1_]);
            _loc1_++;
         }
      }
      
      private function showShapePage(param1:Number) : *
      {
         var _loc4_:* = undefined;
         var _loc5_:MovieClip = null;
         var _loc6_:EmblemShapeSlotBackground = null;
         var _loc2_:Number = 24 * param1;
         var _loc3_:Number = Math.min(24 * (param1 + 1),EmblemShapes.shapeDisplayOrder.length);
         this.shapePickerClips = new Array();
         this.shapePickerTiles = new Array();
         _loc4_ = _loc2_;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = new EmblemShapes.dictionary[EmblemShapes.shapeDisplayOrder[_loc4_]].mc();
            _loc5_.x = 65 + _loc4_ % shapePickerColumns * 110;
            _loc5_.y = 60 + Math.floor((_loc4_ - _loc2_) / shapePickerColumns) * 110;
            _loc5_.name = EmblemShapes.shapeDisplayOrder[_loc4_];
            _loc5_.addEventListener(MouseEvent.CLICK,this.onShapeClicked);
            this.shapePickerClips.push(_loc5_);
            _loc6_ = new EmblemShapeSlotBackground();
            addChild(_loc6_);
            _loc6_.x = _loc5_.x;
            _loc6_.y = _loc5_.y;
            this.shapePickerTiles.push(_loc6_);
            addChild(_loc5_);
            _loc4_++;
         }
         setChildIndex(this.previousPageButton,this.numChildren - 1);
         setChildIndex(this.nextbutton,this.numChildren - 1);
         setChildIndex(this.returnbutton,this.numChildren - 1);
      }
      
      private function onShapeClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new ShapeSelectedEvent(ShapeSelectedEvent.SELECTED,param1.target.name));
      }
      
      private function returnClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new ShapeSelectedEvent(ShapeSelectedEvent.SELECTED,-1));
      }
   }
}

