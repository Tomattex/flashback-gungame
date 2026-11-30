// Readable reference copy - original obfuscated name: §_-Ok§.§_-gj§
package editor
{
   import caurina_transitions.Tweener;
   import levels.*;
   import events.IconEvent;
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.system.System;
   import flash.text.TextField;
   import flash.utils.getTimer;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1499")]
   public class LevelEditorHud extends MovieClip
   {
      
      public static var lightingChangeCooldownMs:Number = 1000;
      
      public var blocktype:TextField;
      
      public var gridbutton:MenuButton;
      
      public var selectblockbutton:MenuButton;
      
      public var lightingbutton:MenuButton;
      
      public var saveKeyText:TextField;
      
      public var blockPalette:EditorBlockPalette;
      
      public var gridStatusText:TextField;
      
      public var lightingtext:TextField;
      
      public var savebutton:MenuButton;
      
      public var selectBlockKeyText:TextField;
      
      private var levelModel:LevelData;
      
      private var _gameLayers:GameWorldLayers;
      
      private var tileRenderer:TileRenderer;
      
      private var _camera:Camera;
      
      private var editCategory:String = "BLOCK";
      
      private var blockID:Number = 1;
      
      private var blockPreview:Bitmap;
      
      private var gridOverlay:EditorGridOverlay;
      
      private var unusedEditorArray:Array;
      
      private var saveMapDialog:SaveLevelWindow;
      
      private var loginRequiredPopup:EditorHelpPanel;
      
      private var lastLightingChangeTime:Number = 0;
      
      private var isPaletteOpen:Boolean = false;
      
      private var editsSinceXpAward:Number = 0;
      
      public function LevelEditorHud(param1:*, param2:*, param3:*, param4:*)
      {
         super();
         this.levelModel = param1;
         this._gameLayers = param2;
         this.tileRenderer = param3;
         this._camera = param4;
         this.addEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage,false,0,true);
         this.addEventListener(Event.REMOVED_FROM_STAGE,this.onEditorRemovedFromStage,false,0,true);
         this.selectblockbutton.addEventListener(MouseEvent.CLICK,this.onToolbarButtonClicked);
         this.gridbutton.addEventListener(MouseEvent.CLICK,this.onToolbarButtonClicked);
         this.lightingbutton.addEventListener(MouseEvent.CLICK,this.onToolbarButtonClicked);
         this.savebutton.addEventListener(MouseEvent.CLICK,this.onToolbarButtonClicked);
         this.blockPreview = new Bitmap();
         this.blockPreview.x = 180;
         this.blockPreview.y = 2;
         this.addChild(this.blockPreview);
         this.blockPreview.bitmapData = param3.tileBitmapDataArray[12].bitmapData[1];
         this.blockPalette.addEventListener(IconEvent.BEEN_CLICKED,this.onPaletteIconClicked);
         this.updateCategoryLabel();
         this.updateKeyHintTexts();
      }
      
      private function updateKeyHintTexts() : *
      {
         var _loc2_:String = null;
         var _loc3_:String = null;
         if(this.gridOverlay)
         {
            _loc2_ = "ON";
         }
         else
         {
            _loc2_ = "OFF";
         }
         this.gridStatusText.htmlText = "<font color=\'#CCCCCC\'>Grid: " + "<font color=\'" + "#FB973C" + "\'>" + _loc2_ + " (" + ChazTools.keyStringFromKeyCode(Settings.$gridKey) + ")";
         if(this.levelModel.lightingID == 0)
         {
            _loc3_ = "Daylight";
         }
         else if(this.levelModel.lightingID == 1)
         {
            _loc3_ = "Dusk";
         }
         else
         {
            _loc3_ = "Night";
         }
         this.lightingtext.htmlText = "<font color=\'#CCCCCC\'>Lighting: " + "<font color=\'" + "#FB973C" + "\'>" + _loc3_ + " (" + ChazTools.keyStringFromKeyCode(Settings.$lightingKey) + ")";
         this.selectBlockKeyText.htmlText = "<font color=\'#CCCCCC\'>Select block " + "<font color=\'" + "#FB973C" + "\'>(" + ChazTools.keyStringFromKeyCode(Settings.$selectBlockKey) + ")";
         this.saveKeyText.htmlText = "<font color=\'#CCCCCC\'>Save " + "<font color=\'" + "#FB973C" + "\'>(" + ChazTools.keyStringFromKeyCode(Settings.$saveKey) + ")";
      }
      
      private function onToolbarButtonClicked(param1:MouseEvent) : *
      {
         switch(param1.target.name)
         {
            case "selectblockbutton":
               this.togglePalette();
               break;
            case "gridbutton":
               this.toggleGrid();
               break;
            case "lightingbutton":
               this.requestLightingChange();
               break;
            case "savebutton":
               this.trySaveMap();
         }
      }
      
      private function onPaletteIconClicked(param1:IconEvent) : *
      {
         this.togglePalette();
         this.blockID = param1.blockID;
         this.editCategory = param1.blockName.toUpperCase();
         this.updateCategoryLabel();
         this.blockPreview.bitmapData = param1.bitmapData;
         SoundManager.playSound(SoundButtonClick);
         if(param1.blockName == "spawn")
         {
            this.blockPreview.y = -10;
         }
         else
         {
            this.blockPreview.y = 0;
         }
      }
      
      public function destroy() : *
      {
         this.removeEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
         this.removeEventListener(Event.REMOVED_FROM_STAGE,this.onEditorRemovedFromStage);
         stage.removeEventListener(MouseEvent.MOUSE_DOWN,this.handleChange);
         stage.removeEventListener(KeyboardEvent.KEY_UP,this.onStageKeyUp);
         if(this.saveMapDialog)
         {
            this.closeSaveMapDialog();
         }
         this.levelModel = null;
         this._gameLayers = null;
         this.tileRenderer = null;
         this._camera = null;
         if(this.gridOverlay)
         {
            this.gridOverlay.destroy();
            this.gridOverlay = null;
         }
         this.blockPalette.destroy();
      }
      
      private function onAddedToStage(param1:Event) : *
      {
         stage.addEventListener(MouseEvent.MOUSE_DOWN,this.handleChange,false,0,true);
         stage.addEventListener(KeyboardEvent.KEY_UP,this.onStageKeyUp,false,0,true);
      }
      
      private function onEditorRemovedFromStage(param1:Event) : *
      {
         stage.removeEventListener(MouseEvent.MOUSE_DOWN,this.handleChange);
         stage.removeEventListener(KeyboardEvent.KEY_UP,this.onStageKeyUp);
      }
      
      private function onStageKeyUp(param1:KeyboardEvent) : void
      {
         if(Boolean(stage && (!stage.focus || !(stage.focus.name == "inputtext" || stage.focus.name == "signposttext"))) && Boolean(GunGameMain.roomBrowser.visible == false) && GunGameMain.openWindowCount == 0)
         {
            switch(param1.keyCode)
            {
               case 80:
                  if(param1.shiftKey)
                  {
                     this.copyLevelCodeToClipboard();
                  }
                  break;
               case Settings.$gridKey:
                  this.toggleGrid();
                  break;
               case Settings.$saveKey:
                  this.trySaveMap();
                  break;
               case Settings.$lightingKey:
                  this.requestLightingChange();
                  break;
               case Settings.$selectBlockKey:
                  this.togglePalette();
            }
         }
      }
      
      private function togglePalette() : *
      {
         if(!this.isPaletteOpen)
         {
            Tweener.addTween(this.blockPalette,{
               "y":-48,
               "time":0.2,
               "transition":"easeOutQuart"
            });
            this.isPaletteOpen = true;
            this.blockPreview.visible = false;
            SoundManager.playSound(SoundEditorPanelSlide);
         }
         else
         {
            Tweener.addTween(this.blockPalette,{
               "y":-260,
               "time":0.2,
               "transition":"easeOutQuart"
            });
            this.isPaletteOpen = false;
            this.blockPreview.visible = true;
            SoundManager.playSound(SoundEditorPanelSlide);
         }
      }
      
      private function updateCategoryLabel() : *
      {
         if(this.editCategory == "BLOCK")
         {
            this.blocktype.text = "Editing: Physical Blocks";
         }
         else if(this.editCategory == "SCENERY")
         {
            this.blocktype.text = "Editing: Scenery";
         }
         else if(this.editCategory == "SPAWN")
         {
            this.blocktype.text = "Editing: Objectives - Spawns";
         }
         else if(this.editCategory == "FLAG")
         {
            this.blocktype.text = "Editing: Objectives - Flags";
         }
         else if(this.editCategory == "MEDIUM")
         {
            this.blocktype.text = "Editing: Fluids";
         }
      }
      
      private function requestLightingChange() : *
      {
         if(GameSession.localPlayerIndex == 0)
         {
            if(this.lastLightingChangeTime < getTimer() - lightingChangeCooldownMs)
            {
               dispatchEvent(new Event("lightingChanged"));
               this.lastLightingChangeTime = getTimer();
               this.updateKeyHintTexts();
            }
         }
      }
      
      private function copyLevelCodeToClipboard() : *
      {
         var _loc2_:* = undefined;
         var _loc1_:String = new String();
         _loc2_ = 0;
         while(_loc2_ < this.levelModel.minimalBrickList.length)
         {
            _loc1_ += "levelDataRaw.minimalBrickList.push(new CompactBrickData(" + this.levelModel.minimalBrickList[_loc2_].x + "," + this.levelModel.minimalBrickList[_loc2_].y + "," + this.levelModel.minimalBrickList[_loc2_].t + "));\n";
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < this.levelModel.minimalSceneryList.length)
         {
            _loc1_ += "levelDataRaw.minimalSceneryList.push(new CompactBrickData(" + this.levelModel.minimalSceneryList[_loc2_].x + "," + this.levelModel.minimalSceneryList[_loc2_].y + "," + this.levelModel.minimalSceneryList[_loc2_].t + "));\n";
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < this.levelModel.minimalSignpostList.length)
         {
            _loc1_ += "levelDataRaw.minimalSignpostList.push(new CompactBrickData(" + this.levelModel.minimalSignpostList[_loc2_].x + "," + this.levelModel.minimalSignpostList[_loc2_].y + "," + this.levelModel.minimalSignpostList[_loc2_].t + "));\n";
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < this.levelModel.minimalSpawnpointList.length)
         {
            _loc1_ += "levelDataRaw.minimalSpawnpointList.push(new CompactBrickData(" + this.levelModel.minimalSpawnpointList[_loc2_].x + "," + this.levelModel.minimalSpawnpointList[_loc2_].y + "," + this.levelModel.minimalSpawnpointList[_loc2_].t + "));\n";
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < this.levelModel.minimalMediumList.length)
         {
            _loc1_ += "levelDataRaw.minimalMediumList.push(new CompactBrickData(" + this.levelModel.minimalMediumList[_loc2_].x + "," + this.levelModel.minimalMediumList[_loc2_].y + "," + this.levelModel.minimalMediumList[_loc2_].t + "));\n";
            _loc2_++;
         }
         if(this.levelModel.flagBaseLocationArray[1])
         {
            _loc1_ += "levelDataRaw.flagBaseLocationArray[1] = new Point(" + this.levelModel.flagBaseLocationArray[1].x + ", " + this.levelModel.flagBaseLocationArray[1].y + ");\n";
         }
         if(this.levelModel.flagBaseLocationArray[2])
         {
            _loc1_ += "levelDataRaw.flagBaseLocationArray[2] = new Point(" + this.levelModel.flagBaseLocationArray[2].x + ", " + this.levelModel.flagBaseLocationArray[2].y + ");\n";
         }
         System.setClipboard(_loc1_);
      }
      
      private function countEditForXp() : *
      {
         if(++this.editsSinceXpAward > 19)
         {
            this.editsSinceXpAward = 0;
            dispatchEvent(new Event("giveXPForEdit"));
         }
      }
      
      private function handleChange(param1:MouseEvent) : void
      {
         var _loc2_:Array = null;
         var _loc3_:Array = null;
         var _loc4_:Array = null;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:* = undefined;
         var _loc9_:* = undefined;
         var _loc10_:* = undefined;
         var _loc11_:* = undefined;
         var _loc12_:* = undefined;
         var _loc13_:* = undefined;
         if((!stage.focus || !(stage.focus.name == "inputtext" || param1.target.name == "joinbutton")) && stage.mouseY < StageSize.playAreaHeight && GunGameMain.roomBrowser.visible == false && GunGameMain.openWindowCount == 0 && !this.isPaletteOpen && stage.mouseY > 27)
         {
            _loc2_ = this.levelModel.minimalBrickList;
            _loc3_ = this.levelModel.minimalSceneryList;
            _loc4_ = this.levelModel.minimalMediumList;
            _loc5_ = Math.floor(this._gameLayers.champions.mouseX / this.levelModel.brickSize);
            _loc6_ = Math.floor(this._gameLayers.champions.mouseY / this.levelModel.brickSize);
            _loc7_ = -1;
            if(_loc5_ < 0 || _loc6_ < 0)
            {
               return;
            }
            this.countEditForXp();
            if(this.editCategory == "BLOCK")
            {
               _loc8_ = 0;
               while(_loc8_ < _loc2_.length)
               {
                  if(_loc2_[_loc8_].x == _loc5_ && _loc2_[_loc8_].y == _loc6_)
                  {
                     _loc7_ = _loc8_;
                     break;
                  }
                  _loc8_++;
               }
               _loc9_ = 0;
               while(_loc9_ < GameSession.world.championArray.length)
               {
                  if(GameSession.world.championArray[_loc9_])
                  {
                     _loc10_ = Math.floor((GameSession.world.championArray[_loc9_].x + 1) / this.levelModel.brickSize);
                     _loc11_ = Math.floor((GameSession.world.championArray[_loc9_].x + GameSession.world.championArray[_loc9_].championWidth - 1) / this.levelModel.brickSize);
                     _loc12_ = Math.floor((GameSession.world.championArray[_loc9_].y + 1) / this.levelModel.brickSize);
                     _loc13_ = Math.floor((GameSession.world.championArray[_loc9_].y + GameSession.world.championArray[_loc9_].championHeight - 1) / this.levelModel.brickSize);
                     if(_loc10_ <= _loc5_ && _loc11_ >= _loc5_ && _loc12_ <= _loc6_ && _loc13_ >= _loc6_)
                     {
                        return;
                     }
                  }
                  _loc9_++;
               }
               if(_loc7_ == -1)
               {
                  GameSession.world.applyLevelEdit("block",true,_loc5_,_loc6_,this.blockID);
                  GameSession.networkEngine.sendStream.send("recvLevelEdit",GameSession.localPlayerIndex,"block",true,_loc5_,_loc6_,this.blockID);
               }
               else
               {
                  GameSession.world.applyLevelEdit("block",false,_loc5_,_loc6_,this.blockID);
                  GameSession.networkEngine.sendStream.send("recvLevelEdit",GameSession.localPlayerIndex,"block",false,_loc5_,_loc6_,this.blockID);
               }
            }
            else if(this.editCategory == "SCENERY")
            {
               _loc8_ = 0;
               while(_loc8_ < _loc3_.length)
               {
                  if(_loc3_[_loc8_].x == _loc5_ && _loc3_[_loc8_].y == _loc6_)
                  {
                     _loc7_ = _loc8_;
                     break;
                  }
                  _loc8_++;
               }
               if(_loc7_ == -1)
               {
                  GameSession.world.applyLevelEdit("scenery",true,_loc5_,_loc6_,this.blockID);
                  GameSession.networkEngine.sendStream.send("recvLevelEdit",GameSession.localPlayerIndex,"scenery",true,_loc5_,_loc6_,this.blockID);
               }
               else
               {
                  GameSession.world.applyLevelEdit("scenery",false,_loc5_,_loc6_,this.blockID);
                  GameSession.networkEngine.sendStream.send("recvLevelEdit",GameSession.localPlayerIndex,"scenery",false,_loc5_,_loc6_,this.blockID);
               }
            }
            else if(this.editCategory == "SPAWN")
            {
               _loc8_ = 0;
               while(_loc8_ < this.levelModel.minimalSpawnpointList.length)
               {
                  if(this.levelModel.minimalSpawnpointList[_loc8_].x == _loc5_ && this.levelModel.minimalSpawnpointList[_loc8_].y == _loc6_)
                  {
                     _loc7_ = _loc8_;
                     break;
                  }
                  _loc8_++;
               }
               if(_loc7_ == -1)
               {
                  GameSession.world.applyLevelEdit("spawn",true,_loc5_,_loc6_,this.blockID);
                  GameSession.networkEngine.sendStream.send("recvLevelEdit",GameSession.localPlayerIndex,"spawn",true,_loc5_,_loc6_,this.blockID);
               }
               else
               {
                  GameSession.world.applyLevelEdit("spawn",false,_loc5_,_loc6_,this.blockID);
                  GameSession.networkEngine.sendStream.send("recvLevelEdit",GameSession.localPlayerIndex,"spawn",false,_loc5_,_loc6_,this.blockID);
               }
            }
            else if(this.editCategory == "FLAG")
            {
               _loc8_ = 1;
               while(_loc8_ < this.levelModel.flagBaseLocationArray.length)
               {
                  if(Boolean(this.levelModel.flagBaseLocationArray[_loc8_]) && Boolean(this.levelModel.flagBaseLocationArray[_loc8_].x == _loc5_) && this.levelModel.flagBaseLocationArray[_loc8_].y == _loc6_)
                  {
                     _loc7_ = _loc8_;
                     break;
                  }
                  _loc8_++;
               }
               if(_loc7_ == -1)
               {
                  GameSession.world.applyLevelEdit("flag",true,_loc5_,_loc6_,this.blockID);
                  GameSession.networkEngine.sendStream.send("recvLevelEdit",GameSession.localPlayerIndex,"flag",true,_loc5_,_loc6_,this.blockID);
               }
               else
               {
                  GameSession.world.applyLevelEdit("flag",false,_loc5_,_loc6_,this.blockID);
                  GameSession.networkEngine.sendStream.send("recvLevelEdit",GameSession.localPlayerIndex,"flag",false,_loc5_,_loc6_,this.blockID);
               }
            }
            else if(this.editCategory == "MEDIUM")
            {
               _loc8_ = 0;
               while(_loc8_ < _loc4_.length)
               {
                  if(_loc4_[_loc8_].x == _loc5_ && _loc4_[_loc8_].y == _loc6_)
                  {
                     _loc7_ = _loc8_;
                     break;
                  }
                  _loc8_++;
               }
               if(_loc7_ == -1)
               {
                  GameSession.world.applyLevelEdit("medium",true,_loc5_,_loc6_,this.blockID);
                  GameSession.networkEngine.sendStream.send("recvLevelEdit",GameSession.localPlayerIndex,"medium",true,_loc5_,_loc6_,this.blockID);
               }
               else
               {
                  GameSession.world.applyLevelEdit("medium",false,_loc5_,_loc6_,this.blockID);
                  GameSession.networkEngine.sendStream.send("recvLevelEdit",GameSession.localPlayerIndex,"medium",false,_loc5_,_loc6_,this.blockID);
               }
            }
         }
      }
      
      public function toggleGrid() : *
      {
         if(this.gridOverlay)
         {
            this.gridOverlay.destroy();
            removeChild(this.gridOverlay);
            this.gridOverlay = null;
         }
         else
         {
            this.gridOverlay = new EditorGridOverlay(this.levelModel,this._camera);
            addChild(this.gridOverlay);
            setChildIndex(this.gridOverlay,0);
         }
         this.updateKeyHintTexts();
      }
      
      private function canSaveMap() : Boolean
      {
         var _loc1_:* = undefined;
         if(this.levelModel.rawLevelData.authorIDArray.length == 0 && GameSession.localPlayerIndex == 0)
         {
            return true;
         }
         if(GunGameMain.localPlayerAccount.loggedIn)
         {
            _loc1_ = 0;
            while(_loc1_ < this.levelModel.rawLevelData.authorIDArray.length)
            {
               if(this.levelModel.rawLevelData.authorIDArray[_loc1_] == GunGameMain.localPlayerAccount.playerStats.userID)
               {
                  return true;
               }
               _loc1_++;
            }
         }
         return false;
      }
      
      private function trySaveMap() : *
      {
         if(GunGameMain.localPlayerAccount.loggedIn && this.canSaveMap())
         {
            this.saveMapDialog = new SaveLevelWindow(this.levelModel.rawLevelData);
            this.saveMapDialog.x = stage.stageWidth / 2;
            this.saveMapDialog.y = 250;
            stage.addChild(this.saveMapDialog);
            this.saveMapDialog.addEventListener("backClicked",this.closeSaveMapDialog);
            ++GunGameMain.openWindowCount;
         }
         else
         {
            this.showLoginRequiredPopup();
         }
      }
      
      private function closeSaveMapDialog(param1:Event = null) : *
      {
         this.saveMapDialog.removeEventListener("backClicked",this.closeSaveMapDialog);
         this.saveMapDialog.destroy();
         stage.removeChild(this.saveMapDialog);
         this.saveMapDialog = null;
         --GunGameMain.openWindowCount;
         stage.focus = GunGameMain.focusTool;
      }
      
      private function showLoginRequiredPopup() : *
      {
         this.loginRequiredPopup = new EditorHelpPanel();
         addChild(this.loginRequiredPopup);
         this.loginRequiredPopup.x = 425;
         this.loginRequiredPopup.y = 300;
         this.loginRequiredPopup.backbutton.addEventListener(MouseEvent.CLICK,this.onLoginRequiredPopupBack);
         ++GunGameMain.openWindowCount;
      }
      
      private function onLoginRequiredPopupBack(param1:MouseEvent) : *
      {
         this.loginRequiredPopup.backbutton.removeEventListener(MouseEvent.CLICK,this.onLoginRequiredPopupBack);
         removeChild(this.loginRequiredPopup);
         this.loginRequiredPopup = null;
         --GunGameMain.openWindowCount;
      }
   }
}

