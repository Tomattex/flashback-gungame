// Readable reference copy - original obfuscated name: §_-LU§
package
{
   import scoreboardui.ScoreboardPanel;
   import combat.*;
   import editor.*;
   import gamemodes.*;
   import levels.*;
   import network.PlayerAccount;
   import beams.*;
   import events.*;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.utils.*;
   import particles.*;
   import projectiles.*;
   import ui.MatchCurrencyDisplay;
   import weapons.*;
   
   public class GameWorld extends MovieClip
   {
      
      private var _gameLayers:GameWorldLayers;
      
      private var levelModel:LevelData;
      
      private var projectileArray:Array;
      
      private var beamArray:Array;
      
      private var _championArray:Array;
      
      private var gibArray:Array;
      
      private var tileRenderer:TileRenderer;
      
      private var _levelEditor:LevelEditorHud;
      
      private var soundManager:SoundManager;
      
      private var particleManager:ParticleManager;
      
      private var _headsUpDisplay:HeadsUpDisplay;
      
      private var _gameController:GameController;
      
      public var pvpEnabled:Boolean = true;
      
      public var editEnabled:Boolean = true;
      
      public var teams:Boolean = false;
      
      public var terrainDamageEnabled:Boolean = true;
      
      public var gameModeDescription:String = "";
      
      private var offscreenIndicators:OffscreenPlayerIndicators;
      
      private var _notificationManager:NotificationManager;
      
      public var experienceBar:XpBar;
      
      public var isTutorial:Boolean;
      
      private var blockRespawnTimeouts:Array;
      
      public var blockRespawnTime:Number = 5000;
      
      public var blockDamageMultiplier:Number = 4;
      
      public var gameCamera:Camera;
      
      public var purchaseWindow:PurchaseWindow;
      
      private var scoreboard:ScoreboardPanel;
      
      private var shopButton:MatchCurrencyDisplay;
      
      public var spriteSheetChampions:Boolean = false;
      
      public function GameWorld(param1:LevelData, param2:GameControllerMatchData, param3:Boolean = false, param4:Boolean = false, param5:Boolean = false)
      {
         super();
         if(param4)
         {
            this.editEnabled = param1.rawLevelData.edit;
            this.pvpEnabled = param1.rawLevelData.pvp;
            this.terrainDamageEnabled = param1.rawLevelData.terrainDamage;
            this.teams = param1.rawLevelData.teams;
            GameSession.bottomBar.updateRoomToggles(this.editEnabled,this.pvpEnabled,this.teams,this.terrainDamageEnabled);
            GameSession.bottomBar.showLevelThemeSong(param1.rawLevelData.youtubeThemeID);
         }
         this.spriteSheetChampions = param5;
         this._gameLayers = new GameWorldLayers(param1);
         this.levelModel = param1;
         this._championArray = new Array();
         this.addChild(this._gameLayers);
         this.projectileArray = new Array();
         this.beamArray = new Array();
         this.gibArray = new Array();
         this.gameCamera = new Camera(this._gameLayers,this.levelModel);
         addChild(this.gameCamera);
         this.gameCamera.addEventListener(CameraEvent.CAMERA_MOVED,this.onCameraMoved);
         this.tileRenderer = new TileRenderer(this.levelModel);
         this.tileRenderer.mouseEnabled = false;
         this.tileRenderer.mouseChildren = false;
         this._gameLayers.tileLayer.addChild(this.tileRenderer);
         this._gameLayers.addEventListener(SignpostEvent.END_EDIT,this.onSignpostEvent);
         this.addEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage,false,0,true);
         this.soundManager = new SoundManager(this);
         this.particleManager = new ParticleManager(this,this._gameLayers);
         if(!param3)
         {
            this.showOffscreenIndicators();
         }
         this._headsUpDisplay = new HeadsUpDisplay(this._championArray);
         addChild(this._headsUpDisplay);
         this.createGameController(param2);
         this._notificationManager = new NotificationManager();
         this._notificationManager.x = 5;
         this._notificationManager.y = 22;
         addChild(this._notificationManager);
         this.isTutorial = param3;
         this.experienceBar = new XpBar();
         var _loc6_:Number = Number(GameSession.players[GameSession.localPlayerIndex].playerStats.xp);
         var _loc7_:Number = Number(GameSession.players[GameSession.localPlayerIndex].playerStats.level);
         var _loc8_:Number = Number(GameSession.players[GameSession.localPlayerIndex].playerStats.xpClanContribution);
         var _loc9_:Number = Number(GameSession.players[GameSession.localPlayerIndex].playerStats.secondaryCurrency);
         this.experienceBar.initialize(_loc6_,_loc7_,_loc8_,_loc9_);
         addChild(this.experienceBar);
         this.experienceBar.x = 425;
         this.experienceBar.y = 1;
         this.blockRespawnTimeouts = new Array();
         this.shopButton = new MatchCurrencyDisplay();
         this.shopButton.x = 765;
         this.shopButton.y = 457;
         addChild(this.shopButton);
         this.shopButton.addEventListener(MouseEvent.CLICK,this.shopClicked);
         this.shopButton.tabEnabled = false;
      }
      
      public function addParticles() : *
      {
         this.particleManager = new ParticleManager(this,this._gameLayers);
      }
      
      public function removeParticles() : *
      {
         this.particleManager.destroy();
         this.particleManager = null;
      }
      
      private function onAddedToStage(param1:Event) : *
      {
         stage.addEventListener(KeyboardEvent.KEY_UP,this.onStageKeyUp,false,0,true);
         stage.addEventListener(KeyboardEvent.KEY_DOWN,this.handleKeyDown,false,0,true);
      }
      
      private function onStageKeyUp(param1:KeyboardEvent) : *
      {
         if(GunGameMain.openWindowCount == 0 && GunGameMain.roomBrowser.visible == false)
         {
            if((this.editEnabled && GameSession.players[GameSession.localPlayerIndex].canEdit != 2 || GameSession.players[GameSession.localPlayerIndex].canEdit == 1) && !this.gameController.areRoomSettingsLocked)
            {
               if(param1.keyCode == Settings.$editKey && (!stage.focus || !(stage.focus.name == "inputtext" || stage.focus.name == "signposttext")))
               {
                  if(this._levelEditor)
                  {
                     this.closeLevelEditor();
                  }
                  else
                  {
                     this._levelEditor = new LevelEditorHud(this.levelModel,this._gameLayers,this.tileRenderer,this.gameCamera);
                     addChild(this._levelEditor);
                     dispatchEvent(new EditorToggleEvent(EditorToggleEvent.EDITOR_OPENED));
                     this.tileRenderer.showDestroyedBlocks = true;
                     setChildIndex(this._headsUpDisplay,this.numChildren - 1);
                     GunGameMain.statTracker.trackMilestone("Editor opened");
                     if(GameSession.localPlayerIndex == 0)
                     {
                        this._levelEditor.addEventListener("lightingChanged",this.onEditorLightingChanged);
                     }
                     this._levelEditor.addEventListener("giveXPForEdit",this.onGiveXPForEdit);
                     GameSession.bottomBar.joinbutton.y = -470;
                     this.experienceBar.y = 10;
                     this._levelEditor.tabChildren = false;
                     this._levelEditor.tabEnabled = false;
                  }
               }
            }
            if(param1.keyCode == Settings.$shopKey && (!stage.focus || !(stage.focus.name == "inputtext" || stage.focus.name == "signposttext")))
            {
               this.togglePurchaseWindow();
            }
            if(param1.keyCode == 27)
            {
               dispatchEvent(new Event("bottomMainMenuClicked",true));
            }
            this.gameController.onReadyKeyDown(param1);
         }
         if(Boolean(param1.keyCode == Settings.$tabKey) && Boolean(this.scoreboard) && (!stage.focus || stage.focus.name != "inputtext"))
         {
            this.scoreboard.destroy();
            this.scoreboard.removeEventListener(KickButtonEvent.KICK_CLICKED,this.onKickButtonClicked);
            stage.removeChild(this.scoreboard);
            this.scoreboard = null;
         }
      }
      
      private function handleKeyDown(param1:KeyboardEvent) : *
      {
         if(param1.keyCode == Settings.$tabKey && !this.scoreboard && (!stage.focus || stage.focus.name != "inputtext"))
         {
            this.scoreboard = new ScoreboardPanel(this);
            this.scoreboard.x = 125;
            this.scoreboard.y = 37;
            stage.addChild(this.scoreboard);
            this.scoreboard.addEventListener(KickButtonEvent.KICK_CLICKED,this.onKickButtonClicked);
         }
      }
      
      private function onKickButtonClicked(param1:KickButtonEvent) : *
      {
         dispatchEvent(new KickButtonEvent(KickButtonEvent.KICK_CLICKED,param1.targetUserID));
      }
      
      public function closeLevelEditor() : *
      {
         this._levelEditor.destroy();
         if(GameSession.localPlayerIndex == 0)
         {
            this._levelEditor.removeEventListener("lightingChanged",this.onEditorLightingChanged);
         }
         this._levelEditor.removeEventListener("giveXPForEdit",this.onGiveXPForEdit);
         removeChild(this._levelEditor);
         this._levelEditor = null;
         this.tileRenderer.showDestroyedBlocks = false;
         dispatchEvent(new EditorToggleEvent(EditorToggleEvent.EDITOR_CLOSED));
         GunGameMain.statTracker.trackMilestone("Editor closed");
         GameSession.bottomBar.joinbutton.y = -500;
         this.experienceBar.y = 1;
         stage.focus = GunGameMain.focusTool;
      }
      
      private function onEditorLightingChanged(param1:Event) : *
      {
         var _loc2_:Number = this.levelData.lightingID + 1;
         if(_loc2_ == 3)
         {
            _loc2_ = 0;
         }
         this.applyLightingPreset(_loc2_);
         this.refreshLighting();
         GameSession.networkEngine.sendStream.send("recvLightingChanged",_loc2_);
      }
      
      private function onGiveXPForEdit(param1:Event) : *
      {
         var _loc4_:Number = NaN;
         var _loc3_:Number = Number(GunGameMain.localPlayerAccount.playerStats.checkXPWithinDailyLimit(20));
         if(_loc3_ > 0)
         {
            _loc4_ = PlayerAccount.xpPerSecondaryCurrency;
            GunGameMain.localPlayerAccount.playerStats.delegateXP(_loc3_);
            GunGameMain.localPlayerAccount.playerStats.increaseSecondaryCurrency(Math.round(_loc3_ / _loc4_));
            this.experienceBar.setXpTargets(GunGameMain.localPlayerAccount.playerStats.xp,GunGameMain.localPlayerAccount.playerStats.level,GunGameMain.localPlayerAccount.playerStats.xpClanContribution,GunGameMain.localPlayerAccount.playerStats.secondaryCurrency);
            GunGameMain.localPlayerAccount.saveAccountToServer();
         }
      }
      
      public function recvLightingChanged(param1:Number) : *
      {
         this.applyLightingPreset(param1);
         this.refreshLighting();
      }
      
      private function applyLightingPreset(param1:Number) : *
      {
         this.levelModel.lightingID = param1;
         this.levelModel.rawLevelData.lightingID = param1;
         switch(param1)
         {
            case 0:
               this.levelModel.blockBaseBrightness = 0.5;
               this.levelModel.sceneryBrightness = 0.9;
               this.levelModel.backgroundBrightness = 0;
               break;
            case 1:
               this.levelModel.blockBaseBrightness = 0.35;
               this.levelModel.sceneryBrightness = 0.75;
               this.levelModel.backgroundBrightness = 0;
               break;
            case 2:
               this.levelModel.blockBaseBrightness = 0.2;
               this.levelModel.sceneryBrightness = 0.6;
               this.levelModel.backgroundBrightness = -50;
         }
      }
      
      private function refreshLighting() : *
      {
         this.tileRenderer.rebuildTileset();
         this._gameLayers.background.changeLighting(this.levelModel.lightingID);
         var _loc1_:* = 0;
         while(_loc1_ < this._championArray.length)
         {
            if(this._championArray[_loc1_])
            {
               this._championArray[_loc1_].changeLighting(this.levelModel.blockBaseBrightness);
            }
            _loc1_++;
         }
      }
      
      public function spawnChampion(param1:Number, param2:Number, param3:Point = null, param4:Boolean = false) : *
      {
         if(!param3)
         {
            param3 = new Point(1382,1150);
         }
         this._championArray[param1] = new Champion(this.levelModel,GameSession.players[param1].playerInputs,param1,param3,param2,GameSession.players[param1].playerStats.currentSetup,this.spriteSheetChampions);
         this._gameLayers.champions.addChild(this._championArray[param1]);
         this._championArray[param1].addEventListener(WeaponFiredEvent.WEAPON_FIRED,this.onChampionFire,false,0,true);
         this._championArray[param1].addEventListener(ChampionDiedEvent.CHAMPION_DIED,this.onChampionDied,false,0,true);
         this._championArray[param1].addEventListener(FallEvent.FALLEN_OFF_BOTTOM,this.onChampionEnvironmentDamage,false,0,true);
         this._championArray[param1].addEventListener(FallEvent.FALL_DAMAGE,this.onChampionEnvironmentDamage,false,0,true);
         this._championArray[param1].addEventListener(SignpostEvent.HIDE_SIGNPOST,this.onSignpostEvent,false,0,true);
         this._championArray[param1].addEventListener(SignpostEvent.SHOW_SIGNPOST,this.onSignpostEvent,false,0,true);
         this._championArray[param1].addEventListener("changeToWater",this.onChampionChangeToWater,false,0,true);
         this._championArray[param1].addEventListener("changeToNormal",this.onChampionChangeToNormal,false,0,true);
         if(param1 == GameSession.localPlayerIndex)
         {
            this.gameCamera.target = this._championArray[param1];
            this._headsUpDisplay.trackedChampionId = param1;
            this._championArray[param1].addEventListener(ImpulseEvent.IMPULSE_FIRED,this.onLocalImpulseFired,false,0,true);
         }
      }
      
      private function onChampionChangeToWater(param1:Event) : *
      {
         this._gameLayers.championsBehind.addChild(param1.target as DisplayObject);
      }
      
      private function onChampionChangeToNormal(param1:Event) : *
      {
         this._gameLayers.champions.addChild(param1.target as DisplayObject);
      }
      
      private function onLocalImpulseFired(param1:ImpulseEvent) : *
      {
         this.gameCamera.nudgeCamera(param1.position.x,param1.position.y);
      }
      
      private function getFreeGibIndex() : Number
      {
         var _loc1_:* = 0;
         while(_loc1_ < this.gibArray.length)
         {
            if(!this.gibArray[_loc1_])
            {
               return _loc1_;
            }
            _loc1_++;
         }
         return _loc1_;
      }
      
      private function onGibExpired(param1:Event) : *
      {
         var _loc2_:Number = Number(param1.target.id);
         this.removeGib(_loc2_);
      }
      
      private function removeGib(param1:Number) : *
      {
         this.gibArray[param1].destroy();
         this._gameLayers.gibs.removeChild(this.gibArray[param1]);
         this.gibArray[param1] = null;
      }
      
      private function onChampionDied(param1:ChampionDiedEvent) : *
      {
         var _loc3_:String = null;
         var _loc4_:OneShotSheetAnimation = null;
         var _loc5_:Point = null;
         var _loc6_:Number = NaN;
         var _loc7_:String = null;
         var _loc2_:Number = Number(this._championArray[param1.target.championID].team);
         if(param1.shooterID != -99)
         {
            _loc4_ = new OneShotSheetAnimation(new BitmapBloodSplatSheet());
            this._gameLayers.champions.addChild(_loc4_);
            _loc4_.x = this._championArray[param1.target.championID].x + 7;
            _loc4_.y = this._championArray[param1.target.championID].y - 45;
         }
         if(param1.killerWeaponType != KillCauseCratered)
         {
            _loc5_ = new Point(param1.vector.x * 1.4 + this._championArray[param1.target.championID].xVelocity,param1.vector.y * 1.4 + this._championArray[param1.target.championID].yVelocity);
            _loc7_ = String(this._championArray[param1.target.championID].team);
            _loc6_ = this.getFreeGibIndex();
            this.gibArray[_loc6_] = new Gib(_loc6_,"head",param1.target.championID,new Point(this._championArray[param1.target.championID].x + 6,this._championArray[param1.target.championID].y + 13),_loc5_,this.levelModel);
            this._gameLayers.gibs.addChild(this.gibArray[_loc6_]);
            this.gibArray[_loc6_].addEventListener("expired",this.onGibExpired);
            _loc6_ = this.getFreeGibIndex();
            this.gibArray[_loc6_] = new Gib(_loc6_,"torso",param1.target.championID,new Point(this._championArray[param1.target.championID].x + 3,this._championArray[param1.target.championID].y + 23),_loc5_,this.levelModel);
            this._gameLayers.gibs.addChild(this.gibArray[_loc6_]);
            this.gibArray[_loc6_].addEventListener("expired",this.onGibExpired);
            _loc6_ = this.getFreeGibIndex();
            this.gibArray[_loc6_] = new Gib(_loc6_,"jetpack",param1.target.championID,new Point(this._championArray[param1.target.championID].x,this._championArray[param1.target.championID].y + 17),_loc5_,this.levelModel);
            this._gameLayers.gibs.addChild(this.gibArray[_loc6_]);
            this.gibArray[_loc6_].addEventListener("expired",this.onGibExpired);
            _loc6_ = this.getFreeGibIndex();
            this.gibArray[_loc6_] = new Gib(_loc6_,"legs",param1.target.championID,new Point(this._championArray[param1.target.championID].x + 3,this._championArray[param1.target.championID].y + 30),_loc5_,this.levelModel);
            this._gameLayers.gibs.addChild(this.gibArray[_loc6_]);
            this.gibArray[_loc6_].addEventListener("expired",this.onGibExpired);
         }
         if(GameSession.localPlayerIndex == 0)
         {
            this.gameController.dropCarriedFlag(param1.target.championID);
         }
         this.removeChampion(param1.target.championID);
         GameSession.players[param1.target.championID].playerInputs.firePressed = false;
         GameSession.players[param1.target.championID].playerInputs.upPressed = false;
         GameSession.players[param1.target.championID].playerInputs.downPressed = false;
         GameSession.players[param1.target.championID].playerInputs.leftPressed = false;
         GameSession.players[param1.target.championID].playerInputs.rightPressed = false;
         if(param1.shooterID != -99)
         {
            if(GameSession.players[param1.shooterID])
            {
               _loc3_ = GameSession.players[param1.shooterID].userName;
            }
            else
            {
               _loc3_ = "suicide696969";
            }
         }
         else
         {
            _loc3_ = "suicide696969";
         }
         this._notificationManager.addKillNotification(_loc3_,GameSession.players[param1.target.championID].userName,param1.killerWeaponType,param1.shooterTeam,_loc2_);
      }
      
      public function removeChampion(param1:Number) : *
      {
         if(stage.focus == this._championArray[param1] || stage.focus == this._championArray[param1].nameLabel.textbox)
         {
            stage.focus = GunGameMain.focusTool;
         }
         dispatchEvent(new ParticleEvent(ParticleEvent.STOP_PARTICLE,1,ParticleJetpackStandard,null,"champion" + String(param1) + "jetpack"));
         dispatchEvent(new SoundEvent(SoundEvent.STOP_SOUND,null,null,"champion" + String(param1) + "jetpack"));
         dispatchEvent(new SoundEvent(SoundEvent.STOP_SOUND,null,null,"champion" + String(param1) + "reloadsound",false));
         this._championArray[param1].removeEventListener(WeaponFiredEvent.WEAPON_FIRED,this.onChampionFire);
         this._championArray[param1].removeEventListener(ChampionDiedEvent.CHAMPION_DIED,this.onChampionDied);
         this._championArray[param1].removeEventListener(FallEvent.FALLEN_OFF_BOTTOM,this.onChampionEnvironmentDamage);
         this._championArray[param1].removeEventListener(FallEvent.FALL_DAMAGE,this.onChampionEnvironmentDamage);
         this._championArray[param1].removeEventListener(SignpostEvent.HIDE_SIGNPOST,this.onSignpostEvent);
         this._championArray[param1].removeEventListener(SignpostEvent.SHOW_SIGNPOST,this.onSignpostEvent);
         this._championArray[param1].removeEventListener("changeToWater",this.onChampionChangeToWater);
         this._championArray[param1].removeEventListener("changeToNormal",this.onChampionChangeToNormal);
         this._championArray[param1].parent.removeChild(this._championArray[param1]);
         this._championArray[param1].destroy();
         this._championArray[param1] = null;
         if(param1 == GameSession.localPlayerIndex)
         {
            this._gameLayers.signpostLayer.hideSignpost();
         }
      }
      
      private function onSignpostEvent(param1:SignpostEvent) : *
      {
         var _loc2_:String = null;
         var _loc3_:Point = null;
         if(param1.type == SignpostEvent.SHOW_SIGNPOST)
         {
            this._gameLayers.signpostLayer.showSignpost(param1.signpostPosition,param1.signpostText,this.levelModel.brickSize);
            if(this.isTutorial)
            {
               if(param1.signpostPosition.x == 204 && param1.signpostPosition.y == 212)
               {
                  GunGameMain.statTracker.trackNUP(0);
                  GunGameMain.statTracker.trackMilestone("Signpost 0 opened");
               }
               else if(param1.signpostPosition.x == 214 && param1.signpostPosition.y == 212)
               {
                  GunGameMain.statTracker.trackNUP(1);
                  GunGameMain.statTracker.trackMilestone("Signpost 1 opened");
               }
               else if(param1.signpostPosition.x == 232 && param1.signpostPosition.y == 212)
               {
                  GunGameMain.statTracker.trackNUP(2);
                  GunGameMain.statTracker.trackMilestone("Signpost 2 opened");
               }
               else if(param1.signpostPosition.x == 255 && param1.signpostPosition.y == 206)
               {
                  GunGameMain.statTracker.trackNUP(3);
                  GunGameMain.statTracker.trackMilestone("Signpost 3 opened (pre cave)");
               }
               else if(param1.signpostPosition.x == 298 && param1.signpostPosition.y == 207)
               {
                  GunGameMain.statTracker.trackNUP(4);
                  GunGameMain.statTracker.trackMilestone("Signpost 4 opened (post cave)");
               }
               else if(param1.signpostPosition.x == 320 && param1.signpostPosition.y == 204)
               {
                  GunGameMain.statTracker.trackMilestone("Signpost 5 opened (q/buyexplain)");
               }
               else if(param1.signpostPosition.x == 352 && param1.signpostPosition.y == 212)
               {
                  GunGameMain.statTracker.trackMilestone("Signpost 6 opened (multiplayergame)");
               }
               else if(param1.signpostPosition.x == 347 && param1.signpostPosition.y == 212)
               {
                  GunGameMain.statTracker.trackMilestone("Signpost 7 opened (createorjoin)");
               }
               else if(param1.signpostPosition.x == 338 && param1.signpostPosition.y == 212)
               {
                  GunGameMain.statTracker.trackMilestone("Signpost 8 opened (click main menu)");
               }
               else if(param1.signpostPosition.x == 330 && param1.signpostPosition.y == 212)
               {
                  GunGameMain.statTracker.trackMilestone("Signpost 9 opened (chat + tab)");
               }
               else if(param1.signpostPosition.x == 319 && param1.signpostPosition.y == 208)
               {
                  GunGameMain.statTracker.trackMilestone("Signpost 10 opened (what are you doing)");
               }
            }
         }
         else if(param1.type == SignpostEvent.HIDE_SIGNPOST)
         {
            if(this._gameLayers.signpostLayer.currentSignpostBubble.isEditingText)
            {
               this._gameLayers.signpostLayer.currentSignpostBubble.endSignpostEdit();
            }
            this._gameLayers.signpostLayer.hideSignpost();
            if(this.isTutorial)
            {
               GunGameMain.statTracker.trackMilestone("Signpost closed");
            }
         }
         else if(param1.type == SignpostEvent.END_EDIT)
         {
            _loc2_ = param1.signpostText;
            _loc3_ = param1.signpostPosition;
            this.setSignpostText(_loc3_,_loc2_);
            GameSession.networkEngine.sendStream.send("recvSignpostEdit",_loc3_.x,_loc3_.y,_loc2_);
         }
      }
      
      public function setSignpostText(param1:Point, param2:String) : *
      {
         var _loc3_:* = 0;
         while(_loc3_ < this.levelModel.minimalSignpostList.length)
         {
            if(this.levelModel.minimalSignpostList[_loc3_].x == param1.x && this.levelModel.minimalSignpostList[_loc3_].y == param1.y)
            {
               this.levelModel.minimalSignpostList[_loc3_].text = param2;
               break;
            }
            _loc3_++;
         }
      }
      
      public function applySuicide(param1:Number) : *
      {
         this._championArray[param1].hitEffectArray.push(new ActiveHitEffect(this._championArray[param1],-99,Suicide,new ChampionHitEffectDefinition("health",ChampionHitEffectDefinition.RELATION_ABSOLUTE,999,1),-1,new Point(0,-10)));
      }
      
      public function onChampionEnvironmentDamage(param1:FallEvent) : *
      {
         var _loc2_:Class = null;
         if(param1.type == FallEvent.FALLEN_OFF_BOTTOM)
         {
            _loc2_ = Class(KillCauseCratered);
         }
         else if(param1.type == FallEvent.FALL_DAMAGE)
         {
            _loc2_ = Class(KillCauseFallDamage);
         }
         this._championArray[param1.championID].hitEffectArray.push(new ActiveHitEffect(this._championArray[param1.championID],-99,_loc2_,new ChampionHitEffectDefinition("health",ChampionHitEffectDefinition.RELATION_ABSOLUTE,param1.amount,1),-1,new Point(0,12)));
         if(_loc2_ == KillCauseFallDamage)
         {
            dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,fallDamageDeath,new Point(this._championArray[param1.championID].x,this._championArray[param1.championID].y),"c" + param1.championID + "fallSound",false));
         }
         var _loc3_:ChampionEnvironmentDamageData = new ChampionEnvironmentDamageData();
         _loc3_.championID = param1.championID;
         _loc3_.damageSourceClass = _loc2_;
         _loc3_.amount = param1.amount;
         GameSession.networkEngine.sendStream.send("recvChampionEnvironmentDamage",_loc3_);
         if(param1.championID == GameSession.localPlayerIndex)
         {
            this._gameLayers.damageFlash.flashForDamage(param1.amount);
         }
      }
      
      public function recvRespawn(param1:Number, param2:Number, param3:Number, param4:Number) : *
      {
         if(this._championArray[param1])
         {
            this.removeChampion(param1);
         }
         GameSession.players[param1].team = param2;
         this.spawnChampion(param1,param2,new Point(param3,param4));
         if(param2 == 0)
         {
            dispatchEvent(new ParticleEvent(ParticleEvent.START_PARTICLE,1,ParticleRespawnNeutral,new Point(param3,param4),"respawn" + String(param1)));
         }
         else if(param2 == 1)
         {
            dispatchEvent(new ParticleEvent(ParticleEvent.START_PARTICLE,1,ParticleRespawnBlue,new Point(param3,param4),"respawn" + String(param1)));
         }
         else if(param2 == 2)
         {
            dispatchEvent(new ParticleEvent(ParticleEvent.START_PARTICLE,1,ParticleRespawnRed,new Point(param3,param4),"respawn" + String(param1)));
         }
         dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,respawnSound,new Point(param3,param4),"respawnsound" + param1,false));
         if(param1 == GameSession.localPlayerIndex)
         {
            this.gameController.closeRespawnWindow();
            this.gameController.clearRespawnTimeouts();
         }
      }
      
      public function applyEnvironmentDamage(param1:ChampionEnvironmentDamageData) : *
      {
         this._championArray[param1.championID].hitEffectArray.push(new ActiveHitEffect(this._championArray[param1.championID],-99,param1.damageSourceClass,new ChampionHitEffectDefinition("health",ChampionHitEffectDefinition.RELATION_ABSOLUTE,param1.amount,1),-1,new Point(0,12)));
         if(param1.damageSourceClass == KillCauseFallDamage)
         {
            dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,fallDamageDeath,new Point(this._championArray[param1.championID].x,this._championArray[param1.championID].y),"c" + param1.championID + "fallSound",false));
         }
         var _loc2_:Number = this._championArray[param1.championID].hitEffectArray.length - 1;
         this._championArray[param1.championID].hitEffectArray[_loc2_].apply();
         if(this._championArray[param1.championID].health <= 0)
         {
            this._championArray[param1.championID].die();
         }
         if(param1.championID == GameSession.localPlayerIndex)
         {
            this._gameLayers.damageFlash.flashForDamage(param1.amount);
         }
      }
      
      public function fireFromActionData(param1:Number, param2:ChampionActionData) : *
      {
         var _loc3_:WeaponFiredEvent = new WeaponFiredEvent(WeaponFiredEvent.WEAPON_FIRED,param2.aimAngle,param1);
         var _loc4_:Class = this.championArray[param1].weapon.weaponData;
         this.onChampionFire(_loc3_,_loc4_);
      }
      
      private function onChampionFire(param1:WeaponFiredEvent, param2:Class = null) : *
      {
         var _loc3_:Class = null;
         var _loc6_:Number = NaN;
         if(!param2)
         {
            _loc3_ = param1.target.weaponData;
         }
         else
         {
            _loc3_ = param2;
         }
         var _loc4_:Number = param1.aimAngle;
         var _loc5_:Number = param1.shooterID;
         if(_loc4_ > -(Math.PI / 2) && _loc4_ < Math.PI / 2)
         {
            _loc6_ = Math.abs(_loc3_.$fullAimDisplaceAmount * Math.cos(Math.PI / 2 - _loc4_));
         }
         else
         {
            _loc6_ = -Math.abs(_loc3_.$fullAimDisplaceAmount * Math.cos(Math.PI / 2 - _loc4_));
         }
         var _loc7_:Number = this._championArray[_loc5_].x + this._championArray[_loc5_].weapon.x + _loc6_ + this._championArray[_loc5_].weapon.bulletSpawnPosition.x * Math.cos(param1.aimAngle);
         var _loc8_:Number = this._championArray[_loc5_].y + this._championArray[_loc5_].weapon.y + this._championArray[_loc5_].weapon.bulletSpawnPosition.y * Math.sin(param1.aimAngle);
         this.fireShots(_loc3_,_loc5_,_loc4_,_loc7_,_loc8_);
      }
      
      public function fireShots(param1:Class, param2:Number, param3:Number, param4:Number, param5:Number) : *
      {
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:Number = NaN;
         var _loc11_:Number = NaN;
         var _loc6_:* = 0;
         while(_loc6_ < param1.$projectilesPerShot)
         {
            _loc8_ = Number(this._championArray[param2].projectileCounter);
            _loc9_ = param2 * 1000 + _loc8_;
            _loc10_ = Number(this._championArray[param2].team);
            _loc11_ = PrecomputedRandomTable.getRandomAt(_loc8_) * param1.$velocityVariance - param1.$velocityVariance / 2;
            if(param1.$projectilesPerShot > 1)
            {
               _loc7_ = -(param1.$spread / 2) + _loc6_ * (param1.$spread / (param1.$projectilesPerShot - 1)) - param1.$angleVariance / 2 + PrecomputedRandomTable.getRandomAt(_loc8_) * param1.$angleVariance;
            }
            else
            {
               _loc7_ = -param1.$angleVariance / 2 + PrecomputedRandomTable.getRandomAt(_loc8_) * param1.$angleVariance;
            }
            if(this.projectileArray[_loc9_])
            {
               this.removeProjectile(_loc9_);
            }
            if(Boolean(this.particleManager) && this.particleManager.hasParticle("projectile" + String(_loc9_)))
            {
               dispatchEvent(new ParticleEvent(ParticleEvent.DELETE_PARTICLE,3,null,null,"projectile" + String(_loc9_)));
            }
            if(this.beamArray[_loc9_])
            {
               this.removeBeam(_loc9_);
            }
            if(Boolean(this.particleManager) && this.particleManager.hasParticle("gunshotparticles" + String(_loc9_)))
            {
               dispatchEvent(new ParticleEvent(ParticleEvent.DELETE_PARTICLE,3,null,null,"gunshotparticles" + String(_loc9_)));
            }
            if(param1.$fireType == "projectile")
            {
               this.spawnProjectile(param1.$projectileType,_loc9_,param4,param5,param3 + _loc7_,param2,_loc10_,param1,_loc11_);
            }
            else if(param1.$fireType == "beam")
            {
               this.spawnBeam(param1.$projectileType,_loc9_,param4,param5,param3 + _loc7_,param2,_loc10_,param1);
            }
            _loc6_++;
         }
         if(param1.$fireSound)
         {
            if(param1.$fireSoundContinuous)
            {
               dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,param1.$fireSound,new Point(param4,param5),"c" + param2 + "gunFireSound",true,param1.$fireRateDelay * 1.5));
            }
            else
            {
               dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,param1.$fireSound,new Point(param4,param5),"c" + param2 + "gunFireSound"));
            }
         }
         if(param1.$muzzleParticleEffects)
         {
            dispatchEvent(new ParticleEvent(ParticleEvent.START_PARTICLE,3,param1.$muzzleParticleEffects,new Point(param4,param5),"gunshotparticles" + _loc9_,new Point(Math.cos(param3),Math.sin(param3))));
         }
      }
      
      private function spawnProjectile(param1:Class, param2:Number, param3:Number, param4:Number, param5:Number, param6:Number, param7:Number, param8:Class, param9:Number) : *
      {
         this.projectileArray[param2] = new param1(this.levelModel,this._championArray,param2,new Point(param3,param4),param5,param6,param7,param8,param9);
         this._gameLayers.projectiles.addChild(this.projectileArray[param2]);
         this.projectileArray[param2].addEventListener(ProjectileEvent.WALL_HIT,this.handleProjectileHitWall,false,0,true);
         this.projectileArray[param2].addEventListener(ProjectileEvent.CHAMPION_HIT,this.onProjectileHitChampion,false,0,true);
         this.projectileArray[param2].addEventListener(ProjectileExpiredEvent.EXPIRED,this.onProjectileExpired,false,0,true);
         this.projectileArray[param2].addEventListener("OUT_OF_BOUNDS",this.onProjectileOutOfBounds,false,0,true);
         this._championArray[param6].applyImpulse(new Point(-Math.cos(param5) * param8.$recoilAmount,-Math.sin(param5) * param8.$recoilAmount));
      }
      
      private function spawnBeam(param1:Class, param2:Number, param3:Number, param4:Number, param5:Number, param6:Number, param7:Number, param8:Class) : *
      {
         this.beamArray[param2] = new Beam(param1,this.levelModel,this._championArray,param2,new Point(param3,param4),param5,param6,param7,param8);
         this._gameLayers.beams.addChild(this.beamArray[param2]);
         this.beamArray[param2].addEventListener(BeamEvent.EXPIRED,this.onBeamExpired,false,0,true);
         if(GameSession.localPlayerIndex == 0)
         {
            this.beamArray[param2].addEventListener(BeamEvent.CHAMPION_HIT,this.onBeamHitChampion,false,0,true);
         }
         this.beamArray[param2].addEventListener(BeamEvent.WALL_HIT,this.handleBeamHitWall,false,0,true);
         this.beamArray[param2].fireBeam();
      }
      
      private function onBeamExpired(param1:BeamEvent) : *
      {
         this.removeBeam(param1.beamID);
      }
      
      private function removeBeam(param1:Number) : *
      {
         if(this.beamArray[param1])
         {
            this.beamArray[param1].removeEventListener(BeamEvent.EXPIRED,this.onBeamExpired);
            if(GameSession.localPlayerIndex == 0)
            {
               this.beamArray[param1].removeEventListener(BeamEvent.CHAMPION_HIT,this.onBeamHitChampion);
            }
            this.beamArray[param1].removeEventListener(BeamEvent.WALL_HIT,this.handleBeamHitWall);
            this.beamArray[param1].destroy();
            this._gameLayers.beams.removeChild(this.beamArray[param1]);
            this.beamArray[param1] = null;
         }
      }
      
      private function onBeamHitChampion(param1:BeamEvent) : *
      {
         var _loc2_:ChampionHitData = null;
         if(this.pvpEnabled)
         {
            if(GameSession.localPlayerIndex == 0)
            {
            }
            _loc2_ = new ChampionHitData();
            _loc2_.championHitID = param1.championHitID;
            _loc2_.projectileType = param1.beamType;
            _loc2_.shooterID = param1.shooterID;
            _loc2_.shooterWeaponType = param1.shooterWeaponType;
            _loc2_.beam = true;
            _loc2_.vector = param1.hitVector;
            _loc2_.position = param1.hitPosition;
            _loc2_.shooterTeam = param1.shooterTeam;
            GameSession.networkEngine.sendStream.send("recvChampionHit",_loc2_);
            this.recvChampionHit(_loc2_);
         }
      }
      
      private function handleBeamHitWall(param1:BeamEvent) : *
      {
         if(this.terrainDamageEnabled)
         {
            this.damageBlock(param1.blockLocation.x,param1.blockLocation.y,param1.shooterWeaponType.$wallDamage);
         }
      }
      
      private function handleProjectileHitWall(param1:ProjectileEvent) : *
      {
         var _loc2_:explo_big1 = null;
         if(this.pvpEnabled)
         {
            if(GameSession.localPlayerIndex == 0)
            {
               this.computeAreaHits(param1.shooterWeaponType,param1.shooterID,param1.shooterTeam,param1.projectileID);
            }
         }
         if(param1.projectileType == ProjectileRocket || param1.projectileType == ProjectileDoomRocket)
         {
            _loc2_ = new explo_big1();
            this._gameLayers.explosionLayer.addChild(_loc2_);
            _loc2_.x = this.projectileArray[param1.projectileID].x;
            _loc2_.y = this.projectileArray[param1.projectileID].y;
         }
         dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,this.projectileArray[param1.projectileID].wallHitSound,new Point(this.projectileArray[param1.projectileID].x,this.projectileArray[param1.projectileID].y)));
         dispatchEvent(new ParticleEvent(ParticleEvent.START_PARTICLE,3,ParticleWall,new Point(this.projectileArray[param1.projectileID].x,this.projectileArray[param1.projectileID].y),null,new Point(-this.projectileArray[param1.projectileID].xVelocity,-this.projectileArray[param1.projectileID].yVelocity)));
         if(this.projectileArray[param1.projectileID].hitParticles)
         {
            dispatchEvent(new ParticleEvent(ParticleEvent.START_PARTICLE,2,this.projectileArray[param1.projectileID].hitParticles,new Point(this.projectileArray[param1.projectileID].x,this.projectileArray[param1.projectileID].y),null,new Point(-this.projectileArray[param1.projectileID].xVelocity,-this.projectileArray[param1.projectileID].yVelocity)));
         }
         this.removeProjectile(param1.projectileID);
         if(this.terrainDamageEnabled)
         {
            this.damageBlock(param1.blockLocation.x,param1.blockLocation.y,param1.shooterWeaponType.$wallDamage);
         }
      }
      
      private function damageBlock(param1:Number, param2:Number, param3:Number) : *
      {
         var _loc4_:Number = NaN;
         var _loc6_:* = undefined;
         var _loc5_:Array = this.levelModel.minimalBrickList;
         param3 *= this.blockDamageMultiplier;
         if(this.levelModel.brickArray[param1][param2].block.health != 99999)
         {
            _loc6_ = 0;
            while(_loc6_ < _loc5_.length)
            {
               if(_loc5_[_loc6_].x == param1 && _loc5_[_loc6_].y == param2)
               {
                  _loc4_ = _loc6_;
                  break;
               }
               _loc6_++;
            }
            _loc5_[_loc4_].health -= param3;
            this.levelModel.brickArray[param1][param2].block.health -= param3;
            if(GameSession.localPlayerIndex != 0 && this.levelModel.brickArray[param1][param2].block.health <= 0)
            {
               _loc5_[_loc4_].health = 1;
               this.levelModel.brickArray[param1][param2].block.health = 1;
            }
            if(this.levelModel.brickArray[param1][param2].block.health <= 0 && GameSession.localPlayerIndex == 0)
            {
               this.blockDestroyed(param1,param2);
               GameSession.networkEngine.sendStream.send("recvBlockDestroyed",param1,param2);
            }
         }
      }
      
      public function blockDestroyed(param1:Number, param2:Number) : *
      {
         var _loc3_:* = undefined;
         this.levelModel.brickArray[param1][param2].block.health = 0;
         if(!GunGameMain.isHeadlessMode)
         {
            this.tileRenderer.refreshTilesAround(param1,param2);
         }
         dispatchEvent(new ParticleEvent(ParticleEvent.START_PARTICLE,1,ParticleBrickDestroy,new Point((param1 + 0.5) * this.levelModel.brickSize,(param2 + 0.5) * this.levelModel.brickSize),"brickDestroy" + String(param1) + String(param2)));
         dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,blockDestroy,new Point((param1 + 0.5) * this.levelModel.brickSize,(param2 + 0.5) * this.levelModel.brickSize),"blockDestroy"));
         if(!this.blockRespawnTimeouts)
         {
            this.blockRespawnTimeouts = new Array();
         }
         if(GameSession.localPlayerIndex == 0)
         {
            _loc3_ = setTimeout(this.respawnBlockHost,this.blockRespawnTime,param1,param2);
            this.blockRespawnTimeouts.push({
               "timeout":_loc3_,
               "x":param1,
               "y":param2
            });
         }
      }
      
      private function respawnBlockHost(param1:Number, param2:Number) : *
      {
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc10_:* = undefined;
         var _loc3_:* = 0;
         while(_loc3_ < this.blockRespawnTimeouts.length)
         {
            if(Boolean(this.blockRespawnTimeouts[_loc3_]) && Boolean(this.blockRespawnTimeouts[_loc3_].x == param1) && this.blockRespawnTimeouts[_loc3_].y == param2)
            {
               clearTimeout(this.blockRespawnTimeouts[_loc3_].timeout);
               this.blockRespawnTimeouts[_loc3_] = null;
               this.blockRespawnTimeouts.splice(_loc3_,1);
            }
            _loc3_++;
         }
         var _loc4_:Boolean = false;
         var _loc9_:* = 0;
         while(_loc9_ < this._championArray.length)
         {
            if(this._championArray[_loc9_])
            {
               _loc5_ = Math.floor((this._championArray[_loc9_].x + 1) / this.levelModel.brickSize);
               _loc6_ = Math.floor((this._championArray[_loc9_].x + this._championArray[_loc9_].championWidth - 1) / this.levelModel.brickSize);
               _loc7_ = Math.floor((this._championArray[_loc9_].y + 1) / this.levelModel.brickSize);
               _loc8_ = Math.floor((this._championArray[_loc9_].y + this._championArray[_loc9_].championHeight - 1) / this.levelModel.brickSize);
               if(_loc5_ <= param1 && _loc6_ >= param1 && _loc7_ <= param2 && _loc8_ >= param2)
               {
                  _loc4_ = true;
                  break;
               }
            }
            _loc9_++;
         }
         if(!_loc4_)
         {
            this.respawnBlock(param1,param2);
            GameSession.networkEngine.sendStream.send("recvRespawnBlock",param1,param2);
         }
         else
         {
            _loc10_ = setTimeout(this.respawnBlockHost,1000,param1,param2);
            this.blockRespawnTimeouts.push({
               "timeout":_loc10_,
               "x":param1,
               "y":param2
            });
         }
      }
      
      public function respawnBlock(param1:Number, param2:Number) : *
      {
         var _loc3_:Number = NaN;
         var _loc4_:Array = this.levelModel.minimalBrickList;
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            if(_loc4_[_loc5_].x == param1 && _loc4_[_loc5_].y == param2)
            {
               _loc3_ = _loc5_;
               break;
            }
            _loc5_++;
         }
         this.levelModel.brickArray[param1][param2].block.health = 100;
         if(!isNaN(_loc3_))
         {
            _loc4_[_loc3_].health = 100;
         }
         if(!GunGameMain.isHeadlessMode)
         {
            this.tileRenderer.refreshTilesAround(param1,param2);
         }
         dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,SoundBlockRespawn,new Point(param1 * this.levelModel.brickSize,param2 * this.levelModel.brickSize),"respawnpop",false));
         dispatchEvent(new ParticleEvent(ParticleEvent.START_PARTICLE,2,ParticleBlockRegen,new Point(param1 * this.levelModel.brickSize,param2 * this.levelModel.brickSize),"blockregen" + String(param1) + String(param2)));
      }
      
      private function computeAreaHits(param1:Class, param2:Number, param3:Number, param4:Number) : *
      {
         var _loc8_:* = undefined;
         var _loc9_:* = undefined;
         var _loc10_:Point = null;
         var _loc11_:Point = null;
         var _loc12_:Number = NaN;
         var _loc13_:Object = null;
         var _loc5_:Number = Number(param1.$areaGibPower);
         var _loc6_:Array = param1.$areaHitEffects;
         var _loc7_:AreaHitData = new AreaHitData();
         _loc7_.championHitList = new Array();
         _loc7_.shooterID = param2;
         _loc7_.shooterWeaponType = param1;
         _loc7_.shooterTeam = param3;
         if(_loc6_)
         {
            _loc8_ = 0;
            while(_loc8_ < _loc6_.length)
            {
               _loc9_ = 0;
               while(_loc9_ < this._championArray.length)
               {
                  if(Boolean(this._championArray[_loc9_]) && Boolean(_loc9_ != param2) && (this._championArray[_loc9_].team != param3 || param3 == 0))
                  {
                     _loc10_ = new Point(this._championArray[_loc9_].x + this._championArray[_loc9_].championWidth / 2,this._championArray[_loc9_].y + this._championArray[_loc9_].championHeight / 2);
                     _loc11_ = new Point(this.projectileArray[param4].x + this.projectileArray[param4].colBoxSize / 2,this.projectileArray[param4].y + this.projectileArray[param4].colBoxSize / 2);
                     _loc12_ = ChazTools.hypotenuse(_loc10_.x - _loc11_.x,_loc10_.y - _loc11_.y);
                     if(_loc12_ < _loc6_[_loc8_].effectRadius)
                     {
                        _loc13_ = new Object();
                        _loc13_.id = _loc9_;
                        _loc13_.vector = new Point(this.projectileArray[param4].xVelocity * _loc5_,this.projectileArray[param4].yVelocity * _loc5_);
                        if(_loc6_[_loc8_].effectRadiusScale)
                        {
                           _loc13_.effectData = new ChampionHitEffectDefinition(_loc6_[_loc8_].effectName,_loc6_[_loc8_].effectRelation,Math.round(_loc6_[_loc8_].effectAmount * (1 - _loc12_ / _loc6_[_loc8_].effectRadius)),_loc6_[_loc8_].effectLength);
                        }
                        else
                        {
                           _loc13_.effectData = new ChampionHitEffectDefinition(_loc6_[_loc8_].effectName,_loc6_[_loc8_].effectRelation,_loc6_[_loc8_].effectAmount,_loc6_[_loc8_].effectLength);
                        }
                        _loc7_.championHitList.push(_loc13_);
                     }
                  }
                  _loc9_++;
               }
               _loc8_++;
            }
         }
         if(_loc7_.championHitList.length > 0)
         {
            GameSession.networkEngine.sendStream.send("recvAreaHitData",_loc7_);
            this.recvAreaHitData(_loc7_);
         }
      }
      
      public function recvAreaHitData(param1:AreaHitData) : *
      {
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc2_:* = 0;
         while(_loc2_ < param1.championHitList.length)
         {
            if(param1.shooterID == GameSession.localPlayerIndex && Boolean(this._championArray[param1.shooterID]))
            {
               dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,SoundHitMarker,new Point(this._championArray[param1.shooterID].x,this._championArray[param1.shooterID].y),"localHitMarkerSound"));
            }
            _loc3_ = Number(param1.championHitList[_loc2_].id);
            _loc4_ = Number(param1.championHitList[_loc2_].effectData);
            this._championArray[_loc3_].hitEffectArray.push(new ActiveHitEffect(this._championArray[param1.championHitList[_loc2_].id],param1.shooterID,param1.shooterWeaponType,param1.championHitList[_loc2_].effectData,param1.shooterTeam,new Point(param1.championHitList[_loc2_].vector.x,param1.championHitList[_loc2_].vector.y)));
            _loc2_++;
         }
      }
      
      private function onProjectileHitChampion(param1:ProjectileEvent) : *
      {
         var _loc2_:ChampionHitData = null;
         if(this.pvpEnabled)
         {
            if(GameSession.localPlayerIndex == 0)
            {
               this.computeAreaHits(param1.shooterWeaponType,param1.shooterID,param1.shooterTeam,param1.projectileID);
            }
            if(this.projectileArray[param1.projectileID].hitParticles)
            {
               dispatchEvent(new ParticleEvent(ParticleEvent.START_PARTICLE,2,this.projectileArray[param1.projectileID].hitParticles,new Point(this.projectileArray[param1.projectileID].x,this.projectileArray[param1.projectileID].y),null,new Point(-this.projectileArray[param1.projectileID].xVelocity,-this.projectileArray[param1.projectileID].yVelocity)));
            }
            _loc2_ = new ChampionHitData();
            _loc2_.championHitID = param1.championHitID;
            _loc2_.projectileID = param1.projectileID;
            _loc2_.projectileType = param1.projectileType;
            _loc2_.shooterID = param1.shooterID;
            _loc2_.shooterWeaponType = param1.shooterWeaponType;
            _loc2_.beam = false;
            _loc2_.vector = param1.hitVector;
            _loc2_.position = new Point(this.projectileArray[param1.projectileID].x,this.projectileArray[param1.projectileID].y);
            _loc2_.shooterTeam = param1.shooterTeam;
            if(GameSession.localPlayerIndex == 0)
            {
               GameSession.networkEngine.sendStream.send("recvChampionHit",_loc2_);
               this.recvChampionHit(_loc2_);
            }
            else
            {
               this.removeProjectile(param1.projectileID);
            }
         }
         else
         {
            this.removeProjectile(param1.projectileID);
         }
      }
      
      private function onProjectileExpired(param1:ProjectileExpiredEvent) : *
      {
         var _loc2_:explo_big1 = null;
         if(param1.explodeOnExpire)
         {
            if(GameSession.localPlayerIndex == 0)
            {
               this.computeAreaHits(param1.shooterWeaponType,param1.shooterID,param1.shooterTeam,param1.projectileID);
            }
            _loc2_ = new explo_big1();
            this._gameLayers.explosionLayer.addChild(_loc2_);
            _loc2_.x = this.projectileArray[param1.projectileID].x + this.projectileArray[param1.projectileID].colBoxSize / 2;
            _loc2_.y = this.projectileArray[param1.projectileID].y + this.projectileArray[param1.projectileID].colBoxSize / 2;
            dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,this.projectileArray[param1.projectileID].championHitSound,new Point(this.projectileArray[param1.projectileID].x,this.projectileArray[param1.projectileID].y)));
         }
         this.removeProjectile(param1.projectileID);
      }
      
      public function recvChampionHit(param1:ChampionHitData) : *
      {
         var _loc5_:* = undefined;
         var _loc6_:explo_big1 = null;
         var _loc7_:Number = NaN;
         var _loc8_:* = undefined;
         var _loc9_:Array = null;
         var _loc10_:Number = NaN;
         if(param1.projectileType == ProjectileRocket || param1.projectileType == ProjectileDoomRocket || param1.projectileType == ProjectileGrenade)
         {
            _loc6_ = new explo_big1();
            this._gameLayers.explosionLayer.addChild(_loc6_);
            _loc6_.x = this._championArray[param1.championHitID].x + this._championArray[param1.championHitID].championWidth / 2;
            _loc6_.y = this._championArray[param1.championHitID].y + this._championArray[param1.championHitID].championHeight / 2;
         }
         dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,param1.projectileType.$championHitSound,param1.position));
         dispatchEvent(new ParticleEvent(ParticleEvent.START_PARTICLE,3,ParticleBlood,param1.position,null,new Point(-param1.vector.x,-param1.vector.y)));
         if(param1.shooterID == GameSession.localPlayerIndex && Boolean(this._championArray[param1.shooterID]))
         {
            dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,SoundHitMarker,new Point(this._championArray[param1.shooterID].x,this._championArray[param1.shooterID].y),"localHitMarkerSound"));
         }
         else if(param1.championHitID == GameSession.localPlayerIndex)
         {
            _loc7_ = Math.floor(Math.random() * 4);
            if(_loc7_ == 0)
            {
               dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,kevlar1,param1.position));
            }
            else if(_loc7_ == 1)
            {
               dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,kevlar2,param1.position));
            }
            else if(_loc7_ == 2)
            {
               dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,kevlar3,param1.position));
            }
            else
            {
               dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,kevlar4,param1.position));
            }
         }
         var _loc2_:Class = param1.shooterWeaponType;
         var _loc3_:Array = _loc2_.$championHitEffects;
         var _loc4_:Number = Number(this._championArray[param1.championHitID].hitEffectArray.length);
         _loc5_ = 0;
         while(_loc5_ < _loc3_.length)
         {
            this._championArray[param1.championHitID].hitEffectArray.push(new ActiveHitEffect(this._championArray[param1.championHitID],param1.shooterID,param1.shooterWeaponType,_loc3_[_loc5_],param1.shooterTeam,param1.vector));
            _loc5_++;
         }
         if(_loc3_.length > 0)
         {
            _loc8_ = _loc4_;
            while(_loc8_ < this._championArray[param1.championHitID].hitEffectArray.length)
            {
               this._championArray[param1.championHitID].hitEffectArray[_loc8_].apply();
               _loc8_++;
            }
            if(this._championArray[param1.championHitID].health <= 0)
            {
               this._championArray[param1.championHitID].die();
            }
         }
         if(param1.championHitID == GameSession.localPlayerIndex)
         {
            this._gameLayers.damageFlash.flashForDamage(_loc3_[0].effectAmount);
         }
         if(this._championArray[param1.shooterID])
         {
            _loc9_ = _loc2_.$ownChampionHitEffects;
            _loc10_ = Number(this._championArray[param1.shooterID].hitEffectArray.length);
            _loc5_ = 0;
            while(_loc5_ < _loc9_.length)
            {
               this._championArray[param1.shooterID].hitEffectArray.push(new ActiveHitEffect(this._championArray[param1.shooterID],param1.shooterID,param1.shooterWeaponType,_loc9_[_loc5_],param1.shooterTeam,param1.vector));
               _loc5_++;
            }
            if(_loc9_.length > 0)
            {
               _loc8_ = _loc10_;
               while(_loc8_ < this._championArray[param1.shooterID].hitEffectArray.length)
               {
                  this._championArray[param1.shooterID].hitEffectArray[_loc8_].apply();
                  _loc8_++;
               }
               if(this._championArray[param1.shooterID].health <= 0)
               {
                  this._championArray[param1.shooterID].die();
               }
            }
         }
         this.removeProjectile(param1.projectileID);
      }
      
      public function zeroChampionHealth(param1:Number) : *
      {
         this.championArray[param1].health = 0;
      }
      
      private function onProjectileOutOfBounds(param1:Event) : *
      {
         this.removeProjectile(param1.target.id);
      }
      
      private function removeProjectile(param1:*) : *
      {
         if(this.projectileArray[param1])
         {
            this.projectileArray[param1].removeEventListener(ProjectileEvent.WALL_HIT,this.handleProjectileHitWall);
            this.projectileArray[param1].removeEventListener(ProjectileEvent.CHAMPION_HIT,this.onProjectileHitChampion);
            this.projectileArray[param1].removeEventListener(ProjectileEvent.EXPIRED,this.onProjectileExpired);
            this.projectileArray[param1].removeEventListener("OUT_OF_BOUNDS",this.onProjectileOutOfBounds);
            this.projectileArray[param1].destroy();
            this._gameLayers.projectiles.removeChild(this.projectileArray[param1]);
            this.projectileArray[param1] = null;
         }
      }
      
      public function applyLevelEdit(param1:String, param2:Boolean, param3:int, param4:int, param5:int) : *
      {
         var _loc10_:* = undefined;
         var _loc11_:* = undefined;
         var _loc12_:* = undefined;
         var _loc13_:* = undefined;
         var _loc6_:Array = this.levelModel.minimalBrickList;
         var _loc7_:Array = this.levelModel.minimalSceneryList;
         var _loc8_:Array = this.levelModel.minimalMediumList;
         if(param3 >= this.levelModel.levelWidth)
         {
            _loc10_ = this.levelModel.levelWidth;
            while(_loc10_ <= param3)
            {
               this.levelModel.brickArray[_loc10_] = new Array();
               _loc11_ = 0;
               while(_loc11_ < Math.max(this.levelModel.levelHeight,param4 + 1))
               {
                  this.levelModel.brickArray[_loc10_][_loc11_] = new LevelCell();
                  _loc11_++;
               }
               _loc10_++;
            }
            this.levelModel.levelWidth = param3 + 1;
         }
         if(param4 >= this.levelModel.levelHeight)
         {
            _loc10_ = 0;
            while(_loc10_ < this.levelModel.levelWidth)
            {
               _loc11_ = this.levelModel.levelHeight;
               while(_loc11_ <= param4)
               {
                  this.levelModel.brickArray[_loc10_][_loc11_] = new LevelCell();
                  _loc11_++;
               }
               _loc10_++;
            }
            this.levelModel.levelHeight = param4 + 1;
         }
         var _loc9_:Number = -1;
         if(param1 == "block")
         {
            _loc12_ = 0;
            while(_loc12_ < _loc6_.length)
            {
               if(_loc6_[_loc12_].x == param3 && _loc6_[_loc12_].y == param4)
               {
                  _loc9_ = _loc12_;
                  break;
               }
               _loc12_++;
            }
            if(param2)
            {
               if(_loc9_ == -1)
               {
                  _loc6_.push(new CompactBrickData(param3,param4,param5));
                  this.levelModel.brickArray[param3][param4].block = new LevelBlock(param5);
                  dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,dirt2,new Point(param3 * this.levelModel.brickSize,param4 * this.levelModel.brickSize)));
               }
            }
            else if(_loc9_ != -1)
            {
               _loc6_.splice(_loc9_,1);
               this.levelModel.brickArray[param3][param4].block = null;
               if(Math.random() < 0.5)
               {
                  dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,SoundBlockDestroyed,new Point(param3 * this.levelModel.brickSize,param4 * this.levelModel.brickSize)));
               }
               else
               {
                  dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,digSound2,new Point(param3 * this.levelModel.brickSize,param4 * this.levelModel.brickSize)));
               }
               if(GameSession.localPlayerIndex == 0)
               {
                  _loc12_ = 0;
                  while(_loc12_ < this.blockRespawnTimeouts.length)
                  {
                     if(Boolean(this.blockRespawnTimeouts[_loc12_]) && Boolean(this.blockRespawnTimeouts[_loc12_].x == param3) && this.blockRespawnTimeouts[_loc12_].y == param4)
                     {
                        clearTimeout(this.blockRespawnTimeouts[_loc12_].timeout);
                        this.blockRespawnTimeouts[_loc12_] = null;
                        this.blockRespawnTimeouts.splice(_loc12_,1);
                        break;
                     }
                     _loc12_++;
                  }
               }
            }
            if(!GunGameMain.isHeadlessMode)
            {
               this.tileRenderer.refreshTilesAround(param3,param4);
            }
         }
         else if(param1 == "scenery")
         {
            _loc12_ = 0;
            while(_loc12_ < _loc7_.length)
            {
               if(_loc7_[_loc12_].x == param3 && _loc7_[_loc12_].y == param4)
               {
                  _loc9_ = _loc12_;
                  break;
               }
               _loc12_++;
            }
            if(param2)
            {
               if(_loc9_ == -1)
               {
                  if(param5 == 11)
                  {
                     this.levelModel.minimalSignpostList.push({
                        "x":param3,
                        "y":param4,
                        "text":"In level edit mode\nPress \'T\' to edit this sign\nAnd Shift-Enter to save :)"
                     });
                  }
                  _loc7_.push(new CompactBrickData(param3,param4,param5));
                  this.levelModel.brickArray[param3][param4].scenery = new LevelScenery(param5);
                  this.tileRenderer.updateSceneryTile(param3,param4);
               }
            }
            else if(_loc9_ != -1)
            {
               _loc7_.splice(_loc12_,1);
               if(param5 == 11)
               {
                  _loc13_ = 0;
                  while(_loc13_ < this.levelModel.minimalSignpostList.length)
                  {
                     if(this.levelModel.minimalSignpostList[_loc13_].x == param3 && this.levelModel.minimalSignpostList[_loc13_].y == param4)
                     {
                        this.levelModel.minimalSignpostList.splice(_loc13_,1);
                        break;
                     }
                     _loc13_++;
                  }
               }
               this.levelModel.brickArray[param3][param4].scenery = null;
            }
         }
         else if(param1 == "spawn")
         {
            _loc12_ = 0;
            while(_loc12_ < this.levelModel.minimalSpawnpointList.length)
            {
               if(this.levelModel.minimalSpawnpointList[_loc12_].x == param3 && this.levelModel.minimalSpawnpointList[_loc12_].y == param4)
               {
                  _loc9_ = _loc12_;
                  break;
               }
               _loc12_++;
            }
            if(param2)
            {
               this.levelModel.minimalSpawnpointList.push(new CompactBrickData(param3,param4,param5));
            }
            else if(_loc9_ != -1)
            {
               this.levelModel.minimalSpawnpointList.splice(_loc12_,1);
            }
         }
         else if(param1 == "flag")
         {
            _loc12_ = 1;
            while(_loc12_ < this.levelModel.flagBaseLocationArray.length)
            {
               if(Boolean(this.levelModel.flagBaseLocationArray[_loc12_]) && Boolean(this.levelModel.flagBaseLocationArray[_loc12_].x == param3) && this.levelModel.flagBaseLocationArray[_loc12_].y == param4)
               {
                  _loc9_ = _loc12_;
                  break;
               }
               _loc12_++;
            }
            if(param2)
            {
               this.levelModel.flagBaseLocationArray[param5] = null;
               this.levelModel.flagLocationArray[param5] = null;
               this.tileRenderer.removeFlagGraphic(param5);
               _loc12_ = 0;
               while(_loc12_ < this._championArray.length)
               {
                  if(Boolean(this._championArray[_loc12_]) && this._championArray[_loc12_].carryingFlag == param5)
                  {
                     this._championArray[_loc12_].carryingFlag = 0;
                  }
                  _loc12_++;
               }
               this.levelModel.flagBaseLocationArray[param5] = new Point(param3,param4);
               this._gameController.returnFlag(param5);
            }
            else
            {
               this.levelModel.flagBaseLocationArray[param5] = null;
               this.levelModel.flagLocationArray[param5] = null;
               _loc12_ = 0;
               while(_loc12_ < this._championArray.length)
               {
                  if(Boolean(this._championArray[_loc12_]) && this._championArray[_loc12_].carryingFlag == param5)
                  {
                     this._championArray[_loc12_].carryingFlag = 0;
                  }
                  _loc12_++;
               }
            }
         }
         else
         {
            param1 = "medium";
            if("medium")
            {
               _loc12_ = 0;
               while(_loc12_ < _loc8_.length)
               {
                  if(_loc8_[_loc12_].x == param3 && _loc8_[_loc12_].y == param4)
                  {
                     _loc9_ = _loc12_;
                     break;
                  }
                  _loc12_++;
               }
               if(param2)
               {
                  if(_loc9_ == -1)
                  {
                     _loc8_.push(new CompactBrickData(param3,param4,param5));
                     this.levelModel.brickArray[param3][param4].medium = new Medium(param5);
                     dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,SoundMediumPlaced,new Point(param3 * this.levelModel.brickSize,param4 * this.levelModel.brickSize)));
                  }
               }
               else if(_loc9_ != -1)
               {
                  _loc8_.splice(_loc9_,1);
                  this.levelModel.brickArray[param3][param4].medium = null;
                  dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,SoundMediumPlaced,new Point(param3 * this.levelModel.brickSize,param4 * this.levelModel.brickSize)));
               }
               if(!GunGameMain.isHeadlessMode)
               {
                  this.tileRenderer.refreshTilesAround(param3,param4);
               }
            }
         }
      }
      
      public function destroy() : *
      {
         var _loc1_:* = undefined;
         stage.removeEventListener(KeyboardEvent.KEY_UP,this.onStageKeyUp);
         stage.removeEventListener(KeyboardEvent.KEY_DOWN,this.handleKeyDown);
         _loc1_ = 0;
         while(_loc1_ < this._championArray.length)
         {
            if(this._championArray[_loc1_])
            {
               this._championArray[_loc1_].destroy();
               this._championArray[_loc1_] = null;
            }
            _loc1_++;
         }
         this.levelModel = null;
         _loc1_ = 0;
         while(_loc1_ < this.projectileArray.length)
         {
            if(this.projectileArray[_loc1_])
            {
               this.removeProjectile(_loc1_);
            }
            _loc1_++;
         }
         this.projectileArray = null;
         var _loc2_:* = 0;
         while(_loc2_ < this.beamArray.length)
         {
            if(this.beamArray[_loc2_])
            {
               this.removeBeam(_loc2_);
            }
            _loc2_++;
         }
         this.beamArray = null;
         this._championArray = null;
         this.tileRenderer.destroy();
         this.tileRenderer = null;
         if(this._levelEditor)
         {
            this._levelEditor.destroy();
            removeChild(this._levelEditor);
            this._levelEditor = null;
         }
         this.soundManager.destroy();
         this.soundManager = null;
         if(this.particleManager)
         {
            this.particleManager.destroy();
            this.particleManager = null;
         }
         this.gameCamera.destroy();
         this.gameCamera = null;
         _loc1_ = 0;
         while(_loc1_ < this.gibArray.length)
         {
            if(this.gibArray[_loc1_])
            {
               this.removeGib(_loc1_);
            }
            _loc1_++;
         }
         this._gameLayers.destroy();
         removeChild(this._gameLayers);
         this._gameLayers = null;
         this._gameController.destroy();
         removeChild(this._gameController);
         this._gameController = null;
         if(this.offscreenIndicators)
         {
            this.hideOffscreenIndicators();
         }
         removeChild(this._notificationManager);
         this._notificationManager.destroy();
         this._notificationManager = null;
         this.closePurchaseWindow();
         if(this.scoreboard)
         {
            this.scoreboard.destroy();
            this.scoreboard.removeEventListener(KickButtonEvent.KICK_CLICKED,this.onKickButtonClicked);
            stage.removeChild(this.scoreboard);
            this.scoreboard = null;
         }
         _loc1_ = 0;
         while(_loc1_ < this.blockRespawnTimeouts.length)
         {
            if(this.blockRespawnTimeouts[_loc1_])
            {
               clearTimeout(this.blockRespawnTimeouts[_loc1_].timeout);
               this.blockRespawnTimeouts[_loc1_] = null;
            }
            _loc1_++;
         }
         this.blockRespawnTimeouts = null;
         this._headsUpDisplay.destroy();
         removeChild(this._headsUpDisplay);
         this._headsUpDisplay = null;
         this.experienceBar.destroy();
         removeChild(this.experienceBar);
         this.experienceBar = null;
         this.shopButton.removeEventListener(MouseEvent.CLICK,this.shopClicked);
         this.shopButton.destroy();
      }
      
      public function spawnMultipleChampions(param1:Array) : *
      {
         var _loc2_:* = 0;
         while(_loc2_ < param1.length)
         {
            if(param1[_loc2_])
            {
               this.spawnChampion(_loc2_,param1[_loc2_].team);
               this._championArray[_loc2_].fullState = param1[_loc2_];
            }
            _loc2_++;
         }
      }
      
      public function championLeft(param1:Number) : *
      {
         if(this._championArray[param1])
         {
            this.gameController.dropCarriedFlag(param1);
            this.removeChampion(param1);
         }
         var _loc2_:* = 0;
         while(_loc2_ < this.projectileArray.length)
         {
            if(this.projectileArray[_loc2_])
            {
               if(this.projectileArray[_loc2_].shooterID == param1)
               {
                  this.removeProjectile(this.projectileArray[_loc2_].id);
               }
            }
            _loc2_++;
         }
      }
      
      public function showOffscreenIndicators() : *
      {
         this.offscreenIndicators = new OffscreenPlayerIndicators(this._championArray,this.gameCamera,this);
         addChild(this.offscreenIndicators);
      }
      
      public function hideOffscreenIndicators() : *
      {
         this.offscreenIndicators.destroy();
         removeChild(this.offscreenIndicators);
         this.offscreenIndicators = null;
      }
      
      private function onCameraMoved(param1:CameraEvent) : *
      {
         this.tileRenderer.cameraMoved(param1.position);
      }
      
      private function onOpenPurchaseWindowEvent(param1:Event) : *
      {
         this.openPurchaseWindow();
      }
      
      public function removeAllChampionsAndProjectiles() : *
      {
         var _loc1_:* = undefined;
         _loc1_ = 0;
         while(_loc1_ < this._championArray.length)
         {
            if(this._championArray[_loc1_])
            {
               this.removeChampion(_loc1_);
            }
            _loc1_++;
         }
         _loc1_ = 0;
         while(_loc1_ < this.projectileArray.length)
         {
            if(this.projectileArray[_loc1_])
            {
               this.removeProjectile(_loc1_);
            }
            _loc1_++;
         }
      }
      
      public function changeGameController(param1:GameControllerMatchData, param2:Boolean) : *
      {
         if(param2)
         {
            this.removeAllChampionsAndProjectiles();
         }
         GameSession.resetAllReadyFlags();
         GameSession.resetTeams();
         this._gameController.returnFlag(1);
         this._gameController.returnFlag(2);
         this._gameController.destroy();
         removeChild(this._gameController);
         this._gameController = null;
         if(param1.controllerClass.$title1 == "Capture the Flag" || param1.controllerClass.$title1 == "Team Deathmatch")
         {
            this.teams = true;
         }
         else if(param1.controllerClass.$title1 == "Deathmatch" || param1.controllerClass.$title1 == "Survival")
         {
            this.teams = false;
         }
         stage.focus = GunGameMain.focusTool;
         this.createGameController(param1);
         this._gameController.resetMatchCurrencyToStart();
         GameSession.resetScores(this._gameController.initialPlayerScore);
      }
      
      private function createGameController(param1:GameControllerMatchData) : *
      {
         GameSession.resetAllReadyFlags();
         GameSession.bottomBar.modeToggle.updateText(param1.controllerClass.$tinyDescription);
         this._gameController = new param1.controllerClass(this,this.levelModel,this._championArray,this.gameCamera,param1.resetItemsEachRound);
         this._gameController.matchData = param1;
         addChild(this._gameController);
         this.gameModeDescription = param1.controllerClass.$tinyDescription;
      }
      
      protected function shopClicked(param1:Event) : *
      {
         this.openPurchaseWindow();
      }
      
      public function closePurchaseWindow() : *
      {
         if(this.purchaseWindow)
         {
            this.purchaseWindow.destroy();
            stage.removeChild(this.purchaseWindow);
            this.purchaseWindow.removeEventListener("quitClicked",this.onPurchaseWindowQuit);
            this.purchaseWindow = null;
            --GunGameMain.openWindowCount;
            if(stage.focus != GameSession.bottomBar.inputtext)
            {
               stage.focus = GunGameMain.focusTool;
            }
         }
      }
      
      public function openPurchaseWindow() : *
      {
         if(!this.purchaseWindow)
         {
            this.purchaseWindow = new PurchaseWindow();
            stage.addChild(this.purchaseWindow);
            this.purchaseWindow.x = (850 - this.purchaseWindow.width) / 2;
            this.purchaseWindow.y = (500 - 400) / 2;
            this.purchaseWindow.addEventListener("quitClicked",this.onPurchaseWindowQuit);
            this.purchaseWindow.tabEnabled = false;
            this.purchaseWindow.tabChildren = false;
            ++GunGameMain.openWindowCount;
         }
      }
      
      public function togglePurchaseWindow() : *
      {
         if(!this.purchaseWindow)
         {
            this.openPurchaseWindow();
         }
         else
         {
            this.closePurchaseWindow();
         }
      }
      
      public function showMoneyRewardPopup(param1:Number, param2:Number) : *
      {
         var _loc3_:MoneyRewardPopup = new MoneyRewardPopup(param2);
         _loc3_.x = this._championArray[param1].x + 30;
         _loc3_.y = this._championArray[param1].y - 5;
         this._gameLayers.champions.addChild(_loc3_);
      }
      
      public function changeLevel(param1:LevelDataRaw) : *
      {
         this.levelModel.rawLevelData = param1;
         this.tileRenderer.changeLevel(this.levelModel);
         GameSession.bottomBar.addSystemMessage("*Changing level!");
         this.editEnabled = param1.edit;
         this.pvpEnabled = param1.pvp;
         this.terrainDamageEnabled = param1.terrainDamage;
         this.teams = param1.teams;
         GameSession.bottomBar.updateRoomToggles(this.editEnabled,this.pvpEnabled,this.teams,this.terrainDamageEnabled);
         GameSession.bottomBar.showLevelThemeSong(param1.youtubeThemeID);
         if(Boolean(!this.editEnabled) && Boolean(this._levelEditor) && GameSession.localPlayerIndex != 0)
         {
            this.closeLevelEditor();
         }
         var _loc3_:GameControllerMatchData = new GameControllerMatchData();
         _loc3_.controllerClass = GameController;
         _loc3_.scores = new Array();
         _loc3_.resetItemsEachRound = false;
         _loc3_.active = false;
         this.changeGameController(_loc3_,true);
         this.gameController.spawnInitialFlags();
         this.applyLightingPreset(this.levelModel.lightingID);
         this.refreshLighting();
      }
      
      public function recvLevelSaved(param1:String, param2:String, param3:Number) : *
      {
         this.levelModel.rawLevelData.id = param3;
         this.levelModel.rawLevelData.name = param1;
         this.levelModel.rawLevelData.description = param2;
      }
      
      private function onPurchaseWindowQuit(param1:Event) : *
      {
         this.closePurchaseWindow();
      }
      
      public function get levelData() : LevelData
      {
         return this.levelModel;
      }
      
      public function set levelData(param1:LevelData) : *
      {
         this.levelModel = param1;
      }
      
      public function get tileLayer() : TileRenderer
      {
         return this.tileRenderer;
      }
      
      public function get championArray() : Array
      {
         return this._championArray;
      }
      
      public function get levelEditor() : LevelEditorHud
      {
         return this._levelEditor;
      }
      
      public function get gameController() : GameController
      {
         return this._gameController;
      }
      
      public function get notificationManager() : NotificationManager
      {
         return this._notificationManager;
      }
      
      public function get gameLayers() : GameWorldLayers
      {
         return this._gameLayers;
      }
      
      public function get headsUpDisplay() : HeadsUpDisplay
      {
         return this._headsUpDisplay;
      }
   }
}

