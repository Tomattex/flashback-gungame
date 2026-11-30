// Readable reference copy - original obfuscated name: §_-HR§
package
{
   import events.*;
   import flash.display.Sprite;
   import flash.events.*;
   
   public class LocalInputController extends Sprite
   {
      
      private var _inputs:PlayerInputs = new PlayerInputs();
      
      private var inputPlayerIndex:Number;
      
      public function LocalInputController(param1:Number)
      {
         super();
         this.inputPlayerIndex = param1;
         this.addEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage,false,0,true);
         GameSession.players[this.inputPlayerIndex].playerInputs = this._inputs;
      }
      
      private function onAddedToStage(param1:Event) : *
      {
         stage.addEventListener(KeyboardEvent.KEY_DOWN,this.handleKeyDown,false,0,true);
         stage.addEventListener(KeyboardEvent.KEY_UP,this.onStageKeyUp,false,0,true);
         stage.addEventListener(MouseEvent.MOUSE_DOWN,this.handleMouseDown,false,0,true);
         stage.addEventListener(MouseEvent.MOUSE_UP,this.handleMouseUp,false,0,true);
         stage.addEventListener(Event.DEACTIVATE,this.onDeactivateReleaseKeys,false,0,true);
         addEventListener(Event.ENTER_FRAME,this.updateMouseWorldPosition,false,0,true);
      }
      
      public function disableFireInput() : *
      {
         stage.removeEventListener(MouseEvent.MOUSE_DOWN,this.handleMouseDown);
         this._inputs.firePressed = false;
      }
      
      public function enableFireInput() : *
      {
         stage.addEventListener(MouseEvent.MOUSE_DOWN,this.handleMouseDown,false,0,true);
      }
      
      public function disableInput() : *
      {
         stage.removeEventListener(KeyboardEvent.KEY_DOWN,this.handleKeyDown);
         stage.removeEventListener(KeyboardEvent.KEY_UP,this.onStageKeyUp);
         stage.removeEventListener(MouseEvent.MOUSE_DOWN,this.handleMouseDown);
         stage.removeEventListener(MouseEvent.MOUSE_UP,this.handleMouseUp);
      }
      
      public function enableInput() : *
      {
         stage.addEventListener(KeyboardEvent.KEY_DOWN,this.handleKeyDown,false,0,true);
         stage.addEventListener(KeyboardEvent.KEY_UP,this.onStageKeyUp,false,0,true);
         stage.addEventListener(MouseEvent.MOUSE_DOWN,this.handleMouseDown,false,0,true);
         stage.addEventListener(MouseEvent.MOUSE_UP,this.handleMouseUp,false,0,true);
      }
      
      private function onStageKeyUp(param1:KeyboardEvent) : *
      {
         switch(param1.keyCode)
         {
            case Settings.$upKey:
               this._inputs.upPressed = false;
               break;
            case Settings.$downKey:
               this._inputs.downPressed = false;
               break;
            case Settings.$leftKey:
               this._inputs.leftPressed = false;
               break;
            case Settings.$rightKey:
               this._inputs.rightPressed = false;
               break;
            case Settings.$reloadKey:
               this._inputs.reloadPressed = false;
               break;
            case Settings.$changeWeaponKey:
               this._inputs.changeWeaponPressed = false;
         }
      }
      
      private function handleKeyDown(param1:KeyboardEvent) : *
      {
         if((!stage.focus || !(stage.focus.name == "inputtext" || stage.focus.name == "signposttext")) && GunGameMain.roomBrowser.visible == false && GunGameMain.openWindowCount == 0)
         {
            switch(param1.keyCode)
            {
               case Settings.$upKey:
                  this._inputs.upPressed = true;
                  break;
               case Settings.$downKey:
                  this._inputs.downPressed = true;
                  break;
               case Settings.$leftKey:
                  this._inputs.leftPressed = true;
                  break;
               case Settings.$rightKey:
                  this._inputs.rightPressed = true;
                  break;
               case Settings.$reloadKey:
                  this._inputs.reloadPressed = true;
                  break;
               case Settings.$changeWeaponKey:
                  this._inputs.changeWeaponPressed = true;
            }
         }
      }
      
      private function handleMouseDown(param1:MouseEvent) : *
      {
         if(stage.mouseY < StageSize.playAreaHeight && GunGameMain.roomBrowser.visible == false && GunGameMain.openWindowCount == 0 && param1.target.name != "shopbutton1" && param1.target.name != "joinbutton" && param1.target.name != "kickbutton")
         {
            this._inputs.firePressed = true;
         }
      }
      
      private function handleMouseUp(param1:MouseEvent) : *
      {
         this._inputs.firePressed = false;
      }
      
      private function updateMouseWorldPosition(param1:Event) : *
      {
         if(GameSession.world)
         {
            this._inputs.mousePosition.x = stage.mouseX + GameSession.world.gameCamera.cameraViewPosition.x;
            this._inputs.mousePosition.y = stage.mouseY + GameSession.world.gameCamera.cameraViewPosition.y;
         }
         else
         {
            this._inputs.mousePosition.x = stage.mouseX;
            this._inputs.mousePosition.y = stage.mouseY;
         }
      }
      
      private function onDeactivateReleaseKeys(param1:Event) : *
      {
         this._inputs.downPressed = false;
         this._inputs.upPressed = false;
         this._inputs.leftPressed = false;
         this._inputs.rightPressed = false;
         this._inputs.firePressed = false;
         this._inputs.reloadPressed = false;
      }
      
      public function destroy() : *
      {
         this.removeEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
         stage.removeEventListener(KeyboardEvent.KEY_DOWN,this.handleKeyDown);
         stage.removeEventListener(KeyboardEvent.KEY_UP,this.onStageKeyUp);
         stage.removeEventListener(MouseEvent.MOUSE_DOWN,this.handleMouseDown);
         stage.removeEventListener(MouseEvent.MOUSE_UP,this.handleMouseUp);
         stage.removeEventListener(Event.DEACTIVATE,this.onDeactivateReleaseKeys);
         removeEventListener(Event.ENTER_FRAME,this.updateMouseWorldPosition);
         this._inputs = null;
         this.inputPlayerIndex = null;
      }
   }
}

