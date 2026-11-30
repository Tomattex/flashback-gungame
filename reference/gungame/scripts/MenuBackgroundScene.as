// Readable reference copy - original obfuscated name: §_-ca§
package
{
   import caurina_transitions.Tweener;
   import levels.LevelDataRaw;
   import levels.LevelData;
   import levels.BuiltInLevels;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Point;
   
   public class MenuBackgroundScene extends MovieClip
   {
      
      public var _background:Background;
      
      public var tileRenderer:TileRenderer;
      
      public var menuWindParticles:WindParticleLayer;
      
      public var menuCameraWaypoints:Array = [new Point(8839,5900),new Point(7780,6150),new Point(6230,5800)];
      
      public var menuCameraPoint:Point = new Point(this.menuCameraWaypoints[0].x,this.menuCameraWaypoints[0].y);
      
      public var menuWaypointIndex:Number = 0;
      
      public var _enabled:Boolean = true;
      
      public function MenuBackgroundScene()
      {
         var _loc2_:LevelDataRaw = null;
         super();
         var _loc1_:Sprite = new Sprite();
         _loc1_.graphics.beginFill(0,0.3);
         _loc1_.graphics.drawRect(0,0,850,600);
         _loc1_.graphics.endFill();
         this.menuWindParticles = new WindParticleLayer();
         this._background = new Background(new BitmapBackgroundDay());
         _loc2_ = BuiltInLevels.ValleyCTF;
         _loc2_.lightingID = 1;
         this.tileRenderer = new TileRenderer(new LevelData(_loc2_));
         this.menuWindParticles.initialize(7);
         addChild(this._background);
         addChild(this.menuWindParticles);
         addChild(this.tileRenderer);
         addEventListener(Event.ENTER_FRAME,this.handleEnterFrame);
         var _loc3_:Number = this.menuCameraWaypoints.length;
         var _loc4_:* = _loc3_ - 2;
         while(_loc4_ > 0)
         {
            this.menuCameraWaypoints.push(this.menuCameraWaypoints[_loc4_]);
            _loc4_--;
         }
         this.tweenFinished();
      }
      
      private function tweenFinished() : *
      {
         ++this.menuWaypointIndex;
         if(this.menuWaypointIndex == this.menuCameraWaypoints.length)
         {
            this.menuWaypointIndex = 0;
         }
         Tweener.addTween(this.menuCameraPoint,{
            "x":this.menuCameraWaypoints[this.menuWaypointIndex].x,
            "y":this.menuCameraWaypoints[this.menuWaypointIndex].y,
            "time":25,
            "transition":"linear",
            "onComplete":this.tweenFinished
         });
      }
      
      private function handleEnterFrame(param1:Event) : *
      {
         this.updateCameraView(this.menuCameraPoint);
      }
      
      private function updateCameraView(param1:Point) : *
      {
         this._background.newCameraPosition(param1);
         this.tileRenderer.cameraMoved(param1);
      }
      
      public function hideMenuBackground() : *
      {
         if(this._enabled)
         {
            removeEventListener(Event.ENTER_FRAME,this.handleEnterFrame);
            this.menuWindParticles.toggle(false);
            Tweener.removeTweens(this.menuCameraPoint);
            this.visible = false;
            this._enabled = false;
            this.tileRenderer.isRenderingEnabled = false;
         }
      }
      
      public function showMenuBackground() : *
      {
         if(!this._enabled)
         {
            addEventListener(Event.ENTER_FRAME,this.handleEnterFrame);
            this.menuWindParticles.toggle(true);
            this.menuCameraPoint.x = this.menuCameraWaypoints[this.menuWaypointIndex].x;
            this.menuCameraPoint.y = this.menuCameraWaypoints[this.menuWaypointIndex].y;
            this.tweenFinished();
            this.visible = true;
            this._enabled = true;
            this.tileRenderer.isRenderingEnabled = true;
         }
      }
      
      public function get windParticles() : WindParticleLayer
      {
         return this.menuWindParticles;
      }
   }
}

