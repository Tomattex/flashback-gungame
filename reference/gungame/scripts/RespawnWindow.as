// Readable reference copy - original obfuscated name: §_-UQ§
package
{
   import caurina_transitions.Tweener;
   import caurina_transitions_properties.ColorShortcuts;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol2163")]
   public class RespawnWindow extends MovieClip
   {
      
      public var nextSpawnButton:SimpleButton;
      
      public var teamNameText:TextField;
      
      public var nextTeamButton:SimpleButton;
      
      public var previousTeamButton:SimpleButton;
      
      public var previousSpawnButton:SimpleButton;
      
      public var spawnbutton:SimpleButton;
      
      public function RespawnWindow()
      {
         super();
         ColorShortcuts.init();
         this.previousSpawnButton.addEventListener(MouseEvent.CLICK,this.onPreviousSpawnClicked);
         this.nextSpawnButton.addEventListener(MouseEvent.CLICK,this.onNextSpawnClicked);
         this.spawnbutton.addEventListener(MouseEvent.CLICK,this.spawnClicked);
         this.nextTeamButton.addEventListener(MouseEvent.CLICK,this.onNextTeamClicked);
         this.previousTeamButton.addEventListener(MouseEvent.CLICK,this.onPreviousTeamClicked);
         this.tabChildren = false;
      }
      
      public function disableSpawnButton() : *
      {
         Tweener.addTween(this.spawnbutton,{
            "_saturation":0,
            "time":0.2
         });
         this.spawnbutton.mouseEnabled = false;
      }
      
      public function enableSpawnButton() : *
      {
         Tweener.addTween(this.spawnbutton,{
            "_saturation":1,
            "time":0.2
         });
         this.spawnbutton.mouseEnabled = true;
      }
      
      public function disableSpawnPointButtons() : *
      {
         Tweener.addTween(this.previousSpawnButton,{
            "_saturation":0,
            "time":0.2
         });
         this.previousSpawnButton.mouseEnabled = false;
         Tweener.addTween(this.nextSpawnButton,{
            "_saturation":0,
            "time":0.2
         });
         this.nextSpawnButton.mouseEnabled = false;
      }
      
      public function enableSpawnPointButtons() : *
      {
         Tweener.addTween(this.previousSpawnButton,{
            "_saturation":1,
            "time":0.2
         });
         this.previousSpawnButton.mouseEnabled = true;
         Tweener.addTween(this.nextSpawnButton,{
            "_saturation":1,
            "time":0.2
         });
         this.nextSpawnButton.mouseEnabled = true;
      }
      
      public function disableTeamButtons() : *
      {
         Tweener.addTween(this.previousTeamButton,{
            "_saturation":0,
            "time":0.2
         });
         this.previousTeamButton.mouseEnabled = false;
         Tweener.addTween(this.nextTeamButton,{
            "_saturation":0,
            "time":0.2
         });
         this.nextTeamButton.mouseEnabled = false;
      }
      
      public function enableTeamButtons() : *
      {
         Tweener.addTween(this.previousTeamButton,{
            "_saturation":1,
            "time":0.2
         });
         this.previousTeamButton.mouseEnabled = true;
         Tweener.addTween(this.nextTeamButton,{
            "_saturation":1,
            "time":0.2
         });
         this.nextTeamButton.mouseEnabled = true;
      }
      
      private function onPreviousSpawnClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("minusclicked"));
         SoundManager.playSound(SoundButtonClick);
      }
      
      private function onNextSpawnClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("plusclicked"));
         SoundManager.playSound(SoundButtonClick);
      }
      
      private function spawnClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("spawnclicked"));
         SoundManager.playSound(SoundButtonClick);
      }
      
      private function onPreviousTeamClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("teamminusclicked"));
         SoundManager.playSound(SoundButtonClick);
      }
      
      private function onNextTeamClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("teamplusclicked"));
         SoundManager.playSound(SoundButtonClick);
      }
   }
}

