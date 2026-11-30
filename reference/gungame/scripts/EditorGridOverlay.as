// Readable reference copy - original obfuscated name: §_-f9§
package
{
   import levels.LevelData;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.Event;
   
   public class EditorGridOverlay extends Sprite
   {
      
      private var levelModel:LevelData;
      
      private var _camera:Camera;
      
      private var gridLinesShape:Shape;
      
      public function EditorGridOverlay(param1:LevelData, param2:Camera)
      {
         super();
         addEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
         this.levelModel = param1;
         this._camera = param2;
      }
      
      private function onAddedToStage(param1:Event) : *
      {
         var _loc2_:* = undefined;
         removeEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
         this.gridLinesShape = new Shape();
         this.gridLinesShape.graphics.lineStyle(1,9612489,1);
         _loc2_ = 0;
         while(_loc2_ < (stage.stageWidth + this.levelModel.brickSize) / this.levelModel.brickSize)
         {
            this.gridLinesShape.graphics.moveTo(_loc2_ * this.levelModel.brickSize,0);
            this.gridLinesShape.graphics.lineTo(_loc2_ * this.levelModel.brickSize,stage.stageHeight + this.levelModel.brickSize);
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < (stage.stageHeight + this.levelModel.brickSize) / this.levelModel.brickSize)
         {
            this.gridLinesShape.graphics.moveTo(0,_loc2_ * this.levelModel.brickSize);
            this.gridLinesShape.graphics.lineTo(stage.stageWidth + this.levelModel.brickSize,_loc2_ * this.levelModel.brickSize);
            _loc2_++;
         }
         addChild(this.gridLinesShape);
         addEventListener(Event.ENTER_FRAME,this.handleEnterFrame);
      }
      
      private function handleEnterFrame(param1:Event) : *
      {
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc2_:Number = this._camera.cameraViewPosition.x;
         if(_loc2_ > 0)
         {
            _loc4_ = _loc2_ % this.levelModel.brickSize;
         }
         else
         {
            _loc4_ = _loc2_;
         }
         var _loc3_:Number = this._camera.cameraViewPosition.y;
         if(_loc3_ > 0)
         {
            _loc5_ = _loc3_ % this.levelModel.brickSize;
         }
         else
         {
            _loc5_ = _loc3_;
         }
         this.gridLinesShape.x = -_loc4_;
         this.gridLinesShape.y = -_loc5_;
      }
      
      public function destroy() : *
      {
         this.levelModel = null;
         this._camera = null;
         removeEventListener(Event.ENTER_FRAME,this.handleEnterFrame);
         removeEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
      }
   }
}

