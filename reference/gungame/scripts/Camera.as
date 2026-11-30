// Readable reference copy - original obfuscated name: §_-5S§
package
{
   import levels.*;
   import events.*;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Point;
   
   public class Camera extends MovieClip
   {
      
      public static var cameraTarget:*;
      
      public static var cameraEasing:Number = 0.1;
      
      public static var mouseLookDivisorX:Number = 2.5;
      
      public static var mouseLookDivisorY:Number = 2.5;
      
      private var _gameLayers:*;
      
      private var levelModel:LevelData;
      
      private var cameraDestination:Point = new Point();
      
      private var lastMousePosition:Point = new Point(mouseX,mouseY);
      
      public var cameraViewPosition:Point = new Point(0,0);
      
      public function Camera(param1:Sprite, param2:*)
      {
         super();
         this._gameLayers = param1;
         this.levelModel = param2;
         addEventListener(Event.ENTER_FRAME,this.updateCameraView,false,0,true);
      }
      
      public static function clearCameraTarget() : *
      {
         cameraTarget = null;
      }
      
      private function onCameraEnterFrame(param1:Event) : *
      {
         this.updateCameraView(param1);
      }
      
      public function destroy() : *
      {
         this._gameLayers = null;
         this.levelModel = null;
         removeEventListener(Event.ENTER_FRAME,this.updateCameraView);
      }
      
      private function updateCameraView(param1:Event) : *
      {
         if(GunGameMain.roomBrowser.visible == false && GunGameMain.openWindowCount == 0 && mouseY < StageSize.playAreaHeight)
         {
            this.lastMousePosition.x = mouseX;
            this.lastMousePosition.y = mouseY;
         }
         if(cameraTarget)
         {
            this.cameraDestination.x = cameraTarget.x - StageSize.stageWidth / 2 + (this.lastMousePosition.x - StageSize.stageWidth / 2) / mouseLookDivisorX;
            this.cameraDestination.y = cameraTarget.y - StageSize.playAreaHeight / 2 + (this.lastMousePosition.y - StageSize.playAreaHeight / 2) / mouseLookDivisorY;
            if(this.cameraDestination.y + StageSize.playAreaHeight > this.levelModel.levelHeight * this.levelModel.brickSize && !GameSession.world.levelEditor)
            {
               this.cameraDestination.y = this.levelModel.levelHeight * this.levelModel.brickSize - StageSize.playAreaHeight;
            }
         }
         this.cameraViewPosition.x -= (this.cameraViewPosition.x - this.cameraDestination.x) * cameraEasing;
         this.cameraViewPosition.y -= (this.cameraViewPosition.y - this.cameraDestination.y) * cameraEasing;
         this._gameLayers.panX = -this.cameraViewPosition.x;
         this._gameLayers.panY = -this.cameraViewPosition.y;
         dispatchEvent(new CameraEvent(CameraEvent.CAMERA_MOVED,this.cameraViewPosition));
         this._gameLayers.background.newCameraPosition(this.cameraViewPosition);
         this._gameLayers.windParticles.newCameraPosition(this.cameraViewPosition);
      }
      
      public function snapCameraToTarget() : *
      {
         if(cameraTarget)
         {
            this.cameraDestination.x = cameraTarget.x - StageSize.stageWidth / 2 + (this.lastMousePosition.x - StageSize.stageWidth / 2) / mouseLookDivisorX;
            this.cameraDestination.y = cameraTarget.y - StageSize.playAreaHeight / 2 + (this.lastMousePosition.y - StageSize.playAreaHeight / 2) / mouseLookDivisorY;
         }
         this.cameraViewPosition.x = this.cameraDestination.x;
         this.cameraViewPosition.y = this.cameraDestination.y;
      }
      
      public function set target(param1:*) : *
      {
         var _loc2_:Boolean = false;
         if(this.cameraDestination.x == 0 && this.cameraDestination.y == 0)
         {
            _loc2_ = true;
         }
         cameraTarget = param1;
         if(_loc2_)
         {
            this.snapCameraToTarget();
         }
      }
      
      public function moveTo(param1:Point) : *
      {
         cameraTarget = null;
         var _loc2_:Boolean = false;
         if(this.cameraDestination.x == 0 && this.cameraDestination.y == 0)
         {
            _loc2_ = true;
         }
         this.cameraDestination.x = param1.x;
         this.cameraDestination.y = param1.y;
         if(_loc2_)
         {
            this.snapCameraToTarget();
         }
      }
      
      public function nudgeCamera(param1:Number, param2:Number) : *
      {
         this.cameraViewPosition.x += param1;
         this.cameraViewPosition.y += param2;
      }
   }
}

