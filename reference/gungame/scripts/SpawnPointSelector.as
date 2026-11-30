// Readable reference copy - original obfuscated name: §_-hY§
package
{
   import events.SpawnSelectedEvent;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol2148")]
   public class SpawnPointSelector extends MovieClip
   {
      
      public var spawntext:TextField;
      
      public var nextSpawnButton:MenuButton;
      
      public var spawnInfoText:TextField;
      
      public var selectTeamButton:MenuButton;
      
      public var spawnTitleText:TextField;
      
      public var previousSpawnButton:MenuButton;
      
      public var spawnbutton:MenuButton;
      
      private var _camera:Camera;
      
      private var spawnPointList:Array;
      
      private var spawnPointIndex:Number;
      
      private var _brickSize:Number;
      
      public function SpawnPointSelector(param1:Camera, param2:Array, param3:Number = 32, param4:Number = 0)
      {
         super();
         this._camera = param1;
         this.spawnPointList = param2;
         this.spawnPointIndex = param4;
         this._brickSize = param3;
         this.previousSpawnButton.addEventListener(MouseEvent.CLICK,this.onPreviousSpawnClicked);
         this.nextSpawnButton.addEventListener(MouseEvent.CLICK,this.onNextSpawnClicked);
         this.spawnbutton.addEventListener(MouseEvent.CLICK,this.spawnClicked);
         this.selectTeamButton.addEventListener(MouseEvent.CLICK,this.selectTeamClicked);
         this.previewSelectedSpawn();
         this.tabEnabled = false;
         this.tabChildren = false;
      }
      
      private function onPreviousSpawnClicked(param1:MouseEvent) : *
      {
         if(--this.spawnPointIndex < 0)
         {
            this.spawnPointIndex = this.spawnPointList.length - 1;
         }
         this.previewSelectedSpawn();
      }
      
      private function onNextSpawnClicked(param1:MouseEvent) : *
      {
         if(++this.spawnPointIndex >= this.spawnPointList.length)
         {
            this.spawnPointIndex = 0;
         }
         this.previewSelectedSpawn();
      }
      
      private function spawnClicked(param1:MouseEvent) : *
      {
         this.dispatchEvent(new SpawnSelectedEvent(SpawnSelectedEvent.SPAWN_SELECTED,new Point(this.spawnPointList[this.spawnPointIndex].x,this.spawnPointList[this.spawnPointIndex].y)));
      }
      
      private function selectTeamClicked(param1:MouseEvent) : *
      {
         this.dispatchEvent(new Event("selectTeamClicked"));
      }
      
      private function previewSelectedSpawn() : *
      {
         this._camera.moveTo(new Point(this.spawnPointList[this.spawnPointIndex].x * this._brickSize - StageSize.stageWidth / 2 + this._brickSize / 2,this.spawnPointList[this.spawnPointIndex].y * this._brickSize - StageSize.playAreaHeight / 2 - 100));
      }
      
      public function destroy() : *
      {
         this._camera = null;
         this.spawnPointList = null;
      }
   }
}

