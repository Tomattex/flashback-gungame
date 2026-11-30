// Readable reference copy - original obfuscated name: §_-R8§.§_-LF§
package emblems
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.geom.ColorTransform;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1942")]
   public class EmblemView extends MovieClip
   {
      
      private var currentEmblemData:EmblemData;
      
      private var layerShapeClips:Array;
      
      private var shapesContainer:Sprite;
      
      private var emblemMask:Sprite;
      
      public function EmblemView(param1:EmblemData)
      {
         super();
         this.currentEmblemData = param1;
         this.shapesContainer = new Sprite();
         this.layerShapeClips = new Array(10);
         this.emblemMask = new Sprite();
         addChild(this.emblemMask);
         this.emblemMask.graphics.lineStyle(3,65280);
         this.emblemMask.graphics.beginFill(255);
         this.emblemMask.graphics.drawRect(0,0,300,250);
         this.emblemMask.graphics.endFill();
         this.shapesContainer.mask = this.emblemMask;
         addChild(this.shapesContainer);
         this.draw();
      }
      
      public function updateEmblemData(param1:EmblemData) : *
      {
         this.currentEmblemData = param1;
         this.draw();
      }
      
      public function draw() : *
      {
         this.clearShapes();
         var _loc1_:* = this.currentEmblemData.emblemLayers.length - 1;
         while(_loc1_ >= 0)
         {
            if(this.currentEmblemData.emblemLayers[_loc1_])
            {
               this.drawLayer(this.currentEmblemData.emblemLayers[_loc1_]);
            }
            _loc1_--;
         }
      }
      
      private function drawLayer(param1:EmblemDataLayer) : *
      {
         var _loc2_:MovieClip = new EmblemShapes.dictionary[param1.vectorID].mc();
         _loc2_.x = param1.position.x;
         _loc2_.y = param1.position.y;
         _loc2_.rotation = param1.rotation;
         _loc2_.scaleX = _loc2_.scaleY = param1.scale;
         var _loc3_:ColorTransform = new ColorTransform();
         _loc3_.color = param1.color;
         _loc2_.transform.colorTransform = _loc3_;
         if(param1.flipX)
         {
            _loc2_.scaleX = -_loc2_.scaleX;
         }
         if(param1.flipY)
         {
            _loc2_.scaleY = -_loc2_.scaleY;
         }
         this.shapesContainer.addChild(_loc2_);
         this.layerShapeClips.push(_loc2_);
      }
      
      public function enableEmblemBitmapCache() : *
      {
         this.shapesContainer.cacheAsBitmap = true;
      }
      
      public function disableEmblemBitmapCache() : *
      {
         this.shapesContainer.cacheAsBitmap = false;
      }
      
      public function clearShapes() : *
      {
         var _loc1_:* = 0;
         while(_loc1_ < this.layerShapeClips.length)
         {
            if(this.layerShapeClips[_loc1_])
            {
               this.shapesContainer.removeChild(this.layerShapeClips[_loc1_]);
               this.layerShapeClips[_loc1_] = null;
            }
            _loc1_++;
         }
         this.layerShapeClips = new Array();
      }
   }
}

