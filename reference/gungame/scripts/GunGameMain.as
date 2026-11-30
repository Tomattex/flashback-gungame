// Readable reference copy - original obfuscated name: §_-eG§
package
{
   import clans.*;
   import adobe_images.PNGEncoder;
   import caurina_transitions.Tweener;
   import emblems.EmblemData;
   import emblems.EmblemDataLayer;
   import gamemodes.*;
   import shop.ShopWindow;
   import levels.*;
   import gameutils.LiveInstanceChecker;
   import mainmenu.*;
   import dialogs.MessageBox;
   import network.*;
   import events.*;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObjectContainer;
   import flash.display.IBitmapDrawable;
   import flash.display.Loader;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.display.StageAlign;
   import flash.display.StageScaleMode;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.net.*;
   import flash.utils.*;
   import items.*;
   import ui.ConnectingWindow;
   import ui.OptionsWindow;
   import weapons.*;
   
   [SWF(width="850",height="600",backgroundColor="#55b4ff",frameRate="35")]
   public class GunGameMain extends MovieClip
   {
      
      public static var championGraphicData:ChampionGraphicData;
      
      public static var localPlayerAccount:PlayerAccount;
      
      public static var physicsClock:PhysicsTicker;
      
      public static var roomBrowser:RoomBrowser;
      
      public static var focusTool:MovieClip;
      
      public static var nearLongitude:Number;
      
      public static var nearLatitude:Number;
      
      public static var nearCountry:String;
      
      public static var domain:String;
      
      public static var statTracker:StatTracker;
      
      public static var menuBackground:MenuBackgroundScene;
      
      public static var menuDimOverlay:Sprite;
      
      public static var latestNewsID:Number;
      
      public static var musicManager:MusicManager;
      
      public static var thumbnailRenderer:LevelThumbnail;
      
      public static var $SpriteBMD:BitmapData;
      
      public static var openWindowCount:Number = 0;
      
      public static var sellRefundRatio:Number = 0.6;
      
      public static var unusedNumber3:Number = 3;
      
      public static var buildVersion:Number = 149;
      
      public static var isHeadlessMode:Boolean = false;
      
      public static var isFirstTimePlayer:Boolean = false;
      
      public static var screenTransitionTime:Number = 1.2;
      
      public static var unusedFlag:Boolean = false;
      
      public static var $SpriteAnimationTimeGap:Number = 85;
      
      public static var $SpriteRunStart:Number = 2;
      
      public static var $SpriteCrouchIdleStart:Number = 5;
      
      public static var $SpriteCrouchStart:Number = 6;
      
      public static var $SpriteMidAirStart:Number = 9;
      
      public static var $SpriteTotalFrames:Number = 11;
      
      public static var $SpriteWidth:Number = 32;
      
      public static var $SpriteHeight:Number = 32;
      
      public static var $showChampionRectangle:Boolean = false;
      
      public static var showWeaponIconOnChampion:Boolean = true;
      
      private var developerConsole:DeveloperConsole;
      
      public var gameSession:GameSession;
      
      private var _loginBox:LoginBox;
      
      private var registerWindow:RegisterBox;
      
      private var startupOverlay:StartupOverlayClip;
      
      private var unusedPurchaseWindow:PurchaseWindow;
      
      private var fpsMeter:FpsCounter;
      
      public var appearanceEditor:CustomiseChampionWindow;
      
      private var _mainMenu:MainMenu;
      
      private var playTimeTracker:PlaytimeTracker;
      
      private var customiseWindow:MainShopWindow;
      
      private var shopWindow:ShopWindow;
      
      private var stageSizeManager:StageSize;
      
      private var levelVault:LevelVault;
      
      private var liveInstanceChecker:LiveInstanceChecker;
      
      private var _updateNews:UpdateNewsWindow;
      
      private var settingsWindow:OptionsWindow;
      
      private var gameTransitionMask:CircleTransitionMask = new CircleTransitionMask();
      
      private var menuTransitionMask:CircleTransitionMask = new CircleTransitionMask();
      
      private var transitionSnapshot:Bitmap;
      
      private var tutorialConnectingWindow:ConnectingWindow;
      
      private var isStartingTutorial:Boolean;
      
      private var clanWindow:ClanScreen;
      
      private var mustRegisterMessageBox:MessageBox;
      
      public function GunGameMain()
      {
         super();
         addEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
      }
      
      public static function enableHeadlessMode() : *
      {
         isHeadlessMode = true;
         Settings.particleDetailLevel = 0;
         SoundManager.isMuted = true;
      }
      
      public static function isDebugPlayer() : Boolean
      {
         var _loc1_:String = new Error().getStackTrace();
         return Boolean(_loc1_) && _loc1_.search(/:[0-9]+]$/m) > -1;
      }
      
      public function openLevelVault() : *
      {
         this.levelVault = new LevelVault();
         addChild(this.levelVault);
         this.levelVault.x = 425;
         this.levelVault.y = 300;
      }
      
      public function allowResize() : *
      {
         stage.removeChild(this.startupOverlay);
         StageSize.isResizeAllowed = true;
      }
      
      public function onAddedToStage(param1:Event) : *
      {
         removeEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
         this.readLoaderDomain();
         Settings.loadSettings();
         var _loc2_:SharedObject = SharedObject.getLocal("gungame/firsttime","/");
         if(_loc2_.data.donefirsttime)
         {
            isFirstTimePlayer = false;
         }
         else
         {
            isFirstTimePlayer = true;
            _loc2_.data.donefirsttime = "yes";
            _loc2_.flush();
         }
         this.stageSizeManager = new StageSize();
         addChild(this.stageSizeManager);
         statTracker = new StatTracker(this);
         this.trashInstantiate();
         stage.scaleMode = StageScaleMode.NO_SCALE;
         stage.align = StageAlign.TOP_LEFT;
         this.createDeveloperConsole();
         physicsClock = new PhysicsTicker();
         menuBackground = new MenuBackgroundScene();
         addChild(menuBackground);
         menuBackground.mask = this.menuTransitionMask;
         menuDimOverlay = new Sprite();
         menuDimOverlay.graphics.beginFill(0,0.2);
         menuDimOverlay.graphics.drawRect(0,0,850,600);
         menuDimOverlay.graphics.endFill();
         addChild(menuDimOverlay);
         this.transitionSnapshot = new Bitmap(new BitmapData(850,600));
         addChild(this.transitionSnapshot);
         this.transitionSnapshot.visible = false;
         this.showLoginBox();
         UnlockableItems.init();
         roomBrowser = new RoomBrowser();
         addChild(roomBrowser);
         roomBrowser.addEventListener(JoinGameEvent.JOIN_GAME,this.onJoinGame);
         roomBrowser.addEventListener(CreateGameEvent.CREATE_GAME,this.onCreateGame);
         roomBrowser.addEventListener("cancelJoinAttempt",this.onCancelJoinAttempt);
         roomBrowser.addEventListener("backButtonPressed",this.onRoomBrowserBack);
         focusTool = new MovieClip();
         addChild(focusTool);
         this.createFpsMeter();
         this.fetchGeoLocation();
         this.startupOverlay = new StartupOverlayClip();
         this.startupOverlay.x = 425;
         this.startupOverlay.y = 300;
         stage.addChild(this.startupOverlay);
         localPlayerAccount = new PlayerAccount(new PlayerStats());
         this._updateNews = new UpdateNewsWindow();
         GunGameMain.latestNewsID = this._updateNews.latestNewsId;
         this._updateNews = null;
         this._mainMenu = new MainMenu(this);
         addChild(this._mainMenu);
         this._mainMenu.visible = false;
         this._mainMenu.addEventListener("joinClicked",this.onJoinClicked);
         this._mainMenu.addEventListener("createClicked",this.onCreateClicked);
         this._mainMenu.addEventListener("quitClicked",this.onQuitClicked);
         this._mainMenu.addEventListener("registerClicked",this.onMainMenuRegisterClicked);
         this._mainMenu.addEventListener("customiseClicked",this.onCustomiseClicked);
         this._mainMenu.addEventListener("logoutClicked",this.onLogoutClicked);
         this._mainMenu.addEventListener("returnClicked",this.onReturnClicked);
         this._mainMenu.addEventListener("tutorialClicked",this.onTutorialClicked);
         this._mainMenu.addEventListener("newsClicked",this.onNewsClicked);
         this._mainMenu.addEventListener("settingsClicked",this.openSettingsWindow);
         this._mainMenu.addEventListener("clanClicked",this.onClanClicked);
         this.playTimeTracker = new PlaytimeTracker();
         addChild(this.playTimeTracker);
         GunGameMain.statTracker.trackMilestone("Login screen");
         thumbnailRenderer = new LevelThumbnail();
         this.liveInstanceChecker = new LiveInstanceChecker();
         this.liveInstanceChecker.initialize();
         musicManager = new MusicManager();
         this.gameTransitionMask.x = 425;
         this.gameTransitionMask.y = 300;
         addChild(this.gameTransitionMask);
         this.gameTransitionMask.visible = false;
         this.gameTransitionMask.mouseEnabled = false;
         this.menuTransitionMask.x = 425;
         this.menuTransitionMask.y = 300;
         var _temp_1:* = this.menuTransitionMask;
         this.menuTransitionMask.scaleY = 240;
         _temp_1.scaleX = 240;
         addChild(this.menuTransitionMask);
         this.menuTransitionMask.visible = false;
         this.menuTransitionMask.mouseEnabled = false;
      }
      
      private function readLoaderDomain() : *
      {
         var _loc2_:DisplayObjectContainer = null;
         var _loc1_:Object = {
            "customLoaderInfo":"http://no_loader",
            "completeLoaderInfo":null
         };
         if(this.loaderInfo.parameters.hasOwnProperty("customLoaderInfo"))
         {
            _loc1_ = this.loaderInfo.parameters;
         }
         else
         {
            _loc2_ = this.parent;
            while(_loc2_)
            {
               if(_loc2_.hasOwnProperty("loader") && _loc2_.hasOwnProperty("rawContent"))
               {
                  _loc1_ = Object(_loc2_).loader.vars;
                  break;
               }
               _loc2_ = _loc2_.parent;
            }
         }
         domain = _loc1_.customLoaderInfo.split("/")[2];
      }
      
      public function createFpsMeter() : *
      {
         this.fpsMeter = new FpsCounter();
         addChild(this.fpsMeter);
         this.fpsMeter.y = 460;
         this.fpsMeter.visible = false;
      }
      
      private function onFpsMeasured(param1:FpsEvent) : *
      {
         try
         {
            if(GameSession.localPlayerIndex == 0)
            {
               this.gameSession.recvFps(0,param1.fps);
            }
            else
            {
               GameSession.networkEngine.sendStream.send("recvFps",GameSession.localPlayerIndex,param1.fps);
            }
         }
         catch(e:Error)
         {
         }
      }
      
      private function showComingSoonWindow() : *
      {
         var _loc1_:GameModeSelectPanel = new GameModeSelectPanel();
         _loc1_.x = 200;
         _loc1_.y = 100;
         addChild(_loc1_);
      }
      
      private function showLoginBox() : *
      {
         var handleGuestPressed:Function = null;
         var handleLoginPressed:Function = null;
         var loginCallback:Function = null;
         handleGuestPressed = function(param1:LoginEvent):*
         {
            if(param1.guestName.toLowerCase().indexOf("chaz") >= 0)
            {
               return;
            }
            var _loc2_:String = param1.guestName.split("<").join("");
            _loc2_ = _loc2_.split(">").join("");
            _loc2_ = _loc2_.split("&").join("+");
            _loc2_ += " (guest)";
            var _loc3_:SharedObject = SharedObject.getLocal("gungame/login","/");
            _loc3_.data.guestusername = _loc2_;
            _loc3_.flush();
            localPlayerAccount.userName = _loc2_;
            localPlayerAccount.setUpAsGuest();
            removeChild(_loginBox);
            _loginBox = null;
            statTracker.trackMilestone("Guest name entered, at join game screen");
            _mainMenu.show();
            if(GunGameMain.isFirstTimePlayer)
            {
            }
         };
         handleLoginPressed = function(param1:LoginEvent):*
         {
            var _loc2_:SharedObject = null;
            if(param1.remember)
            {
               _loc2_ = SharedObject.getLocal("gungame/login","/");
               _loc2_.data.loginusername = param1.username;
               _loc2_.data.loginpassword = param1.password;
               _loc2_.flush();
            }
            localPlayerAccount.login(param1.username,param1.password,loginCallback);
         };
         loginCallback = function(param1:String):*
         {
            if(param1 == "login_success")
            {
               removeChild(_loginBox);
               _loginBox = null;
               _mainMenu.show();
               stage.focus = focusTool;
            }
            else if(param1 == "username_not_found")
            {
               _loginBox.accounts.toptext.text = "Username not found!";
               _loginBox.buttonReset();
            }
            else if(param1 == "password_incorrect")
            {
               _loginBox.accounts.toptext.text = "Password incorrect!";
               _loginBox.buttonReset();
            }
            else if(param1 == "data_incomplete")
            {
               _loginBox.accounts.toptext.text = "Data incomplete!";
               _loginBox.buttonReset();
            }
            else if(param1 == "hash_failed")
            {
               _loginBox.accounts.toptext.text = "Security failed";
               _loginBox.buttonReset();
            }
         };
         var savedUsername:SharedObject = SharedObject.getLocal("gungame/login","/");
         var defaultName:String = "";
         var defaultPass:String = "";
         var defaultGuest:String = "Bob";
         var gotSavedLogin:Boolean = false;
         if(savedUsername.data.loginusername)
         {
            defaultName = savedUsername.data.loginusername;
            gotSavedLogin = true;
         }
         if(savedUsername.data.loginpassword)
         {
            defaultPass = savedUsername.data.loginpassword;
         }
         if(savedUsername.data.username)
         {
            defaultGuest = savedUsername.data.username;
         }
         this._loginBox = new LoginBox(gotSavedLogin);
         this._loginBox.x = 0;
         this._loginBox.y = 0;
         addChild(this._loginBox);
         this._loginBox.alpha = 0;
         Tweener.addTween(this._loginBox,{
            "alpha":1,
            "time":0.4,
            "transition":"linear"
         });
         this._loginBox.accounts.usernametext.text = defaultName;
         this._loginBox.accounts.passwordtext.text = defaultPass;
         this._loginBox.guests.guesttext.text = defaultGuest;
         if(savedUsername.data.loginusername)
         {
            this._loginBox.accounts.rememberbox.on = true;
         }
         this._loginBox.addEventListener(LoginEvent.GUEST_PRESSED,handleGuestPressed);
         this._loginBox.addEventListener(LoginEvent.LOGIN_PRESSED,handleLoginPressed);
      }
      
      private function startTutorial() : *
      {
         this.startGameSession(null,"Tutorial","a",16,"Tutorial");
         this.isStartingTutorial = true;
         stage.focus = focusTool;
         this.scheduleNewUserTimeMetrics();
      }
      
      private function scheduleNewUserTimeMetrics() : *
      {
         setTimeout(statTracker.trackNUST,10000,"10s");
         setTimeout(statTracker.trackNUST,30000,"30s");
         setTimeout(statTracker.trackNUST,60000,"1m");
         setTimeout(statTracker.trackNUST,120000,"2m");
         setTimeout(statTracker.trackNUST,300000,"5m");
         setTimeout(statTracker.trackNUST,600000,"10m");
         setTimeout(statTracker.trackNUST,1200000,"20m");
         setTimeout(statTracker.trackNUST,1800000,"30m");
         setTimeout(statTracker.trackNUST,3600000,"60m");
      }
      
      public function showRoomBrowser() : *
      {
         roomBrowser.visible = true;
         setChildIndex(roomBrowser,this.numChildren - 1);
         roomBrowser.getRoomList();
      }
      
      public function hideRoomBrowser() : *
      {
         roomBrowser.visible = false;
         stage.focus = focusTool;
      }
      
      private function onJoinGame(param1:JoinGameEvent) : *
      {
         if(this.gameSession)
         {
            this.destroyGameSession(true);
         }
         roomBrowser.showConnectingWindow();
         this._mainMenu.hide();
         this.startGameSession(param1.address);
         this.isStartingTutorial = false;
         setChildIndex(roomBrowser,this.numChildren - 1);
         GunGameMain.statTracker.trackMilestone("Attempting to join game");
      }
      
      private function onCreateGame(param1:CreateGameEvent) : *
      {
         var _loc2_:String = null;
         if(param1.password.toLowerCase().indexOf("&") >= 0)
         {
            return;
         }
         if(this.gameSession)
         {
            this.destroyGameSession(true);
         }
         roomBrowser.showConnectingWindow();
         roomBrowser.tellUserCreatingGame();
         _loc2_ = param1.roomName.split("<").join("");
         _loc2_ = _loc2_.split(">").join("");
         _loc2_ = _loc2_.split("&").join("+");
         this._mainMenu.hide();
         this.startGameSession(null,_loc2_,param1.password,param1.maxPlayers,param1.levelName,param1.levelDataRaw);
         this.isStartingTutorial = false;
      }
      
      private function onCancelJoinAttempt(param1:Event) : *
      {
         if(this.gameSession)
         {
            this.destroyGameSession(true,false);
         }
         this.showRoomBrowser();
         roomBrowser.hideConnectingWindow();
         this._mainMenu.show();
         menuDimOverlay.visible = true;
      }
      
      private function onRoomBrowserBack(param1:Event) : *
      {
         roomBrowser.visible = false;
         stage.focus = focusTool;
      }
      
      private function destroyGameSession(param1:Boolean = false, param2:Boolean = true) : *
      {
         var destroyAnimationComplete:Function = null;
         var silent:Boolean = param1;
         var animate:Boolean = param2;
         destroyAnimationComplete = function():*
         {
            transitionSnapshot.visible = false;
         };
         if(animate)
         {
            this.captureTransitionSnapshot(this.gameSession);
            this.transitionSnapshot.mask = this.gameTransitionMask;
            this.gameTransitionMask.scaleX = this.gameTransitionMask.scaleY = 240;
         }
         this.gameSession.destroy();
         this.gameSession.removeEventListener("bottomMainMenuClicked",this.onBottomMainMenuClicked);
         this.gameSession.removeEventListener("bottomUnlocksClicked",this.onBottomUnlocksClicked);
         this.gameSession.removeEventListener("joinedRoomSuccessfully",this.onJoinedRoomSuccessfully);
         this.gameSession.removeEventListener("connectionTimeout",this.onConnectionTimeout);
         this.gameSession.removeEventListener("connectionEstablished",this.onConnectionEstablished);
         this.gameSession.removeEventListener("connectionRefused",this.onConnectionRefused);
         this.gameSession.removeEventListener("hostEnforcesBan",this.onHostEnforcesBan);
         this.gameSession.removeEventListener("beenKicked",this.handleBeenKicked);
         removeChild(this.gameSession);
         this.gameSession = null;
         menuBackground.showMenuBackground();
         if(animate)
         {
            this.gameTransitionMask.scaleX = this.gameTransitionMask.scaleY = 240;
            Tweener.addTween(this.gameTransitionMask,{
               "scaleX":1,
               "scaleY":1,
               "time":screenTransitionTime,
               "transition":"easeOutQuint",
               "onComplete":destroyAnimationComplete
            });
            if(!silent)
            {
               SoundManager.playSound(SoundMenuTransition);
            }
         }
      }
      
      private function captureTransitionSnapshot(param1:IBitmapDrawable) : *
      {
         this.transitionSnapshot.bitmapData.draw(param1);
         this.transitionSnapshot.visible = true;
      }
      
      public function startGameSession(param1:String = null, param2:String = "", param3:String = "", param4:Number = 0, param5:String = "", param6:LevelDataRaw = null) : *
      {
         openWindowCount = 0;
         this.gameSession = new GameSession(param1,param2,param3,param4,param5,param6);
         addChild(this.gameSession);
         this.gameSession.tabChildren = false;
         this.gameSession.tabEnabled = false;
         this.gameSession.addEventListener("bottomMainMenuClicked",this.onBottomMainMenuClicked);
         this.gameSession.addEventListener("bottomUnlocksClicked",this.onBottomUnlocksClicked);
         this.gameSession.addEventListener("joinedRoomSuccessfully",this.onJoinedRoomSuccessfully);
         this.gameSession.addEventListener("createdRoomSuccessfully",this.onCreatedRoomSuccessfully);
         this.gameSession.addEventListener("createdTutorialSuccessfully",this.onCreatedTutorialSuccessfully);
         this.gameSession.addEventListener("connectionTimeout",this.onConnectionTimeout);
         this.gameSession.addEventListener("connectionEstablished",this.onConnectionEstablished);
         this.gameSession.addEventListener("connectionRefused",this.onConnectionRefused);
         this.gameSession.addEventListener("hostEnforcesBan",this.onHostEnforcesBan);
         this.gameSession.addEventListener("beenKicked",this.handleBeenKicked);
         this.gameSession.addEventListener("allfinished",this.onAllFinished);
         setChildIndex(menuDimOverlay,this.numChildren - 1);
         menuDimOverlay.visible = false;
         setChildIndex(this._mainMenu,this.numChildren - 1);
         setChildIndex(this.fpsMeter,this.numChildren - 1);
         setChildIndex(roomBrowser,this.numChildren - 1);
         this.gameSession.mask = this.gameTransitionMask;
         var _temp_1:* = this.gameTransitionMask;
         this.gameTransitionMask.scaleY = 1;
         _temp_1.scaleX = 1;
      }
      
      private function onAllFinished(param1:Event) : *
      {
         this.playEnterGameTransition();
      }
      
      public function playEnterGameTransition() : *
      {
         var newMSComplete:Function = null;
         newMSComplete = function():*
         {
            menuBackground.hideMenuBackground();
            gameTransitionMask.visible = false;
            gameSession.mask = null;
         };
         Tweener.addTween(this.gameTransitionMask,{
            "scaleX":240,
            "scaleY":240,
            "time":screenTransitionTime,
            "transition":"easeOutQuint",
            "onComplete":newMSComplete
         });
         SoundManager.playSound(SoundMenuTransition);
      }
      
      public function unusedEmptyMethod() : *
      {
      }
      
      private function onBottomMainMenuClicked(param1:Event) : *
      {
         this._mainMenu.show();
         if(Boolean(this.gameSession.currentWorld) && this.gameSession.currentWorld.gameController is GameControllerTutorial)
         {
            statTracker.trackNUP(5);
         }
         menuDimOverlay.visible = true;
      }
      
      private function onBottomUnlocksClicked(param1:Event) : *
      {
         this.openCustomiseWindow();
         ++GunGameMain.openWindowCount;
      }
      
      private function onJoinedRoomSuccessfully(param1:Event) : *
      {
         this.captureTransitionSnapshot(roomBrowser);
         roomBrowser.hideConnectingWindow();
         roomBrowser.visible = false;
         stage.focus = focusTool;
         statTracker.trackNUP(6);
      }
      
      private function onCreatedRoomSuccessfully(param1:Event) : *
      {
         this.captureTransitionSnapshot(roomBrowser);
         roomBrowser.hideConnectingWindow();
         this.hideRoomBrowser();
      }
      
      private function onConnectionTimeout(param1:Event) : *
      {
         if(GameSession.networkEngine.isHost)
         {
            if(this.isStartingTutorial)
            {
               this.tutorialConnectingWindow.biggertext.text = "Connection failed";
               this.tutorialConnectingWindow.statustext.text = "Opening port 1935 may fix this problem.";
            }
            else
            {
               roomBrowser.tellUserConnectionFailed();
            }
         }
         else
         {
            roomBrowser.tellUserConnectionTimedOut();
         }
      }
      
      private function onConnectionEstablished(param1:Event) : *
      {
         roomBrowser.tellUserConnectionEstablished();
      }
      
      private function onConnectionRefused(param1:Event) : *
      {
         roomBrowser.tellUserConnectionRefused();
      }
      
      private function onHostEnforcesBan(param1:Event) : *
      {
         var _loc2_:String = GameSession.networkEngine.farPeerID;
         roomBrowser.addToRoomBanList(_loc2_);
         roomBrowser.tellUserKicked();
         this.destroyGameSession();
         musicManager.changeToPiano();
      }
      
      private function handleBeenKicked(param1:Event) : *
      {
         var temp:MessageBox = null;
         var kickNotificationDiscard:Function = null;
         var e:Event = param1;
         kickNotificationDiscard = function(param1:Event):*
         {
            _mainMenu.show();
            removeChild(temp);
            temp = null;
         };
         var roomID:String = GameSession.networkEngine.farPeerID;
         roomBrowser.addToRoomBanList(roomID);
         this.destroyGameSession();
         musicManager.changeToPiano();
         temp = new MessageBox("Kicked","You have been kicked","Ok",true);
         addChild(temp);
         temp.x = 286;
         temp.y = 212;
         temp.addEventListener("buttonClicked",kickNotificationDiscard);
      }
      
      private function createDeveloperConsole() : *
      {
         this.developerConsole = new DeveloperConsole(this);
         stage.addChild(this.developerConsole);
         stage.addEventListener(KeyboardEvent.KEY_UP,this.onDeveloperConsoleKey);
      }
      
      private function onDeveloperConsoleKey(param1:KeyboardEvent) : void
      {
         if(isDebugPlayer() == true)
         {
            if(param1.keyCode == 223 || param1.shiftKey && param1.ctrlKey && param1.keyCode == 89)
            {
               this.developerConsole.toggle();
               if(this.developerConsole.isOpen())
               {
                  ++GunGameMain.openWindowCount;
               }
               else
               {
                  --GunGameMain.openWindowCount;
               }
            }
            if(param1.keyCode == 75)
            {
            }
         }
      }
      
      public function fetchGeoLocation() : void
      {
         var randomShit:Number;
         var variables:URLVariables;
         var myLoader:URLLoader = null;
         var request:URLRequest = null;
         var handleLoaderError:Function = null;
         var onDataLoad:Function = null;
         handleLoaderError = function(param1:IOErrorEvent):*
         {
            myLoader.load(request);
         };
         onDataLoad = function(param1:Event):*
         {
            nearLongitude = param1.target.data["longitude"];
            nearLatitude = param1.target.data["latitude"];
            nearCountry = param1.target.data["country"];
         };
         myLoader = new URLLoader();
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         randomShit = Math.floor(Math.random() * 100000) + 1;
         request = new URLRequest("http://www.multiplayer.gg/gungame/scripts/fetchlocationcache.php");
         request.method = URLRequestMethod.POST;
         variables = new URLVariables();
         variables.ignorethis = randomShit;
         variables.basePasswordString = NetworkEngine.basePasswordString;
         request.data = variables;
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         myLoader.load(request);
         myLoader.addEventListener(Event.COMPLETE,onDataLoad);
         myLoader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
      
      public function showOffscreenIndicators() : *
      {
         this.gameSession.currentWorld.showOffscreenIndicators();
      }
      
      public function hideOffscreenIndicators() : *
      {
         this.gameSession.currentWorld.hideOffscreenIndicators();
      }
      
      public function debugBuyFlakCannon() : *
      {
         if(GameSession.localPlayerIndex == 0)
         {
            GameSession.applyItemPurchase(GameSession.localPlayerIndex,WD_Flakcannon);
            GameSession.networkEngine.sendStream.send("recvBuyItemComplete",GameSession.localPlayerIndex,getQualifiedClassName(WD_Flakcannon));
         }
         else
         {
            GameSession.applyItemPurchase(GameSession.localPlayerIndex,WD_Flakcannon);
            GameSession.networkEngine.sendStream.send("recvItemBuyRequest",GameSession.localPlayerIndex,getQualifiedClassName(WD_Flakcannon));
         }
      }
      
      public function debugBuyDoomLauncher() : *
      {
         if(GameSession.localPlayerIndex == 0)
         {
            GameSession.applyItemPurchase(GameSession.localPlayerIndex,WD_DoomLauncher);
            GameSession.networkEngine.sendStream.send("recvBuyItemComplete",GameSession.localPlayerIndex,getQualifiedClassName(WD_DoomLauncher));
         }
         else
         {
            GameSession.applyItemPurchase(GameSession.localPlayerIndex,WD_DoomLauncher);
            GameSession.networkEngine.sendStream.send("recvItemBuyRequest",GameSession.localPlayerIndex,getQualifiedClassName(WD_DoomLauncher));
         }
      }
      
      public function debugMakePlayerRich(param1:Number) : *
      {
         if(GameSession.players[param1])
         {
            if(GameSession.localPlayerIndex == 0)
            {
               this.gameSession.recvMakeRich(param1);
            }
            else
            {
               GameSession.networkEngine.sendStream.send("recvMakeRich",param1);
            }
         }
      }
      
      public function debugLoadUfoLevel() : *
      {
         this.gameSession.currentWorld.levelData.rawLevelData = BuiltInLevels.getLevelByName("UFO");
      }
      
      private function trashInstantiate() : *
      {
         var _loc1_:SomeObject = new SomeObject();
         _loc1_ = null;
         var _loc2_:CompactBrickData = new CompactBrickData();
         _loc2_ = null;
         var _loc3_:LevelDataRaw = new LevelDataRaw();
         _loc3_ = null;
         var _loc4_:PlayerData = new PlayerData();
         _loc4_ = null;
         var _loc5_:PlayerInputs = new PlayerInputs();
         _loc5_ = null;
         var _loc6_:ChampionActionData = new ChampionActionData();
         _loc6_ = null;
         var _loc7_:ChampionHitData = new ChampionHitData();
         _loc7_ = null;
         var _loc8_:ChampionEnvironmentDamageData = new ChampionEnvironmentDamageData();
         _loc8_ = null;
         var _loc9_:JukeBoxData = new JukeBoxData();
         _loc9_ = null;
         var _loc10_:AreaHitData = new AreaHitData();
         _loc10_ = null;
         var _loc11_:ChampionHitEffectDefinition = new ChampionHitEffectDefinition();
         _loc11_ = null;
         var _loc12_:GameControllerMatchData = new GameControllerMatchData();
         _loc12_ = null;
         var _loc13_:ChampionGraphicData = new ChampionGraphicData();
         _loc13_ = null;
         var _loc14_:PlayerStats = new PlayerStats();
         _loc14_ = null;
         var _loc15_:JetpackNoob = new JetpackNoob();
         _loc15_ = null;
         var _loc16_:EmblemData = new EmblemData();
         _loc16_ = null;
         var _loc17_:EmblemDataLayer = new EmblemDataLayer();
         _loc17_ = null;
      }
      
      private function onJoinClicked(param1:Event) : *
      {
         this.showRoomBrowser();
         roomBrowser.showJoinWindow();
      }
      
      private function onCreateClicked(param1:Event) : *
      {
         this.showRoomBrowser();
         roomBrowser.showCreateWindow(null);
      }
      
      private function onQuitClicked(param1:Event) : *
      {
         this.destroyGameSession();
         musicManager.changeToPiano();
         this._mainMenu.updateForGameState();
      }
      
      private function onMainMenuRegisterClicked(param1:Event) : *
      {
         this.registerWindow = new RegisterBox();
         addChild(this.registerWindow);
         this.registerWindow.x = 475;
         this.registerWindow.y = 300;
         this.registerWindow.alpha = 0;
         Tweener.addTween(this.registerWindow,{
            "alpha":1,
            "x":425,
            "time":0.4,
            "delay":0.3,
            "transition":"easeInOutBack"
         });
         this.registerWindow.addEventListener(LoginEvent.REGISTER_PRESSED,this.handleRegisterStart);
         this.registerWindow.addEventListener("closeClicked",this.closeRegisterWindow);
         this.registerWindow.registerUsernameText.text = GunGameMain.localPlayerAccount.userName;
         this._mainMenu.setMenuInteractive(false);
         this._mainMenu.fadeOutAndHide();
         ++GunGameMain.openWindowCount;
      }
      
      private function handleRegisterStart(param1:LoginEvent) : *
      {
         if(Boolean(param1.username) && Boolean(param1.password))
         {
            localPlayerAccount.register(param1.username,param1.email,param1.password,this.onRegisterResult,param1.remember);
            this.registerWindow.showStatusMessage("Registering...");
         }
      }
      
      private function onRegisterResult(param1:String) : *
      {
         if(param1 == "register_success")
         {
            this.closeRegisterWindow();
            this._mainMenu.updatePlayerInfo();
            this._mainMenu.hideRegisterButton();
            GunGameMain.statTracker.trackAccountCreated();
            GunGameMain.statTracker.trackNUP(8);
            if(this.gameSession)
            {
               if(GameSession.localPlayerIndex == 0)
               {
                  this.gameSession.recvPlayerNameChange(GameSession.localPlayerIndex,GunGameMain.localPlayerAccount.userName);
               }
               else
               {
                  GameSession.networkEngine.sendStream.send("recvPlayerNameChange",GameSession.localPlayerIndex,GunGameMain.localPlayerAccount.userName);
               }
            }
         }
         else if(param1 == "data_incomplete")
         {
            this.registerWindow.showStatusMessage("Data incomplete",true);
         }
         else if(param1 == "username_invalid")
         {
            this.registerWindow.showStatusMessage("Username invalid, please choose another",true);
         }
         else if(param1 == "username_taken")
         {
            this.registerWindow.showStatusMessage("Username taken, please choose another",true);
         }
         else if(param1 == "hash_failed")
         {
            this.registerWindow.showStatusMessage("Security failed",true);
         }
         else if(param1 == "ip_found")
         {
            this.registerWindow.showStatusMessage("Your IP has already registered, please wait 24 hours",true);
         }
      }
      
      private function closeRegisterWindow(param1:Event = null) : *
      {
         Tweener.addTween(this.registerWindow,{
            "alpha":0,
            "x":375,
            "time":0.4,
            "transition":"easeInOutBack",
            "onComplete":this.onRegisterWindowClosed
         });
      }
      
      private function onRegisterWindowClosed() : *
      {
         removeChild(this.registerWindow);
         this.registerWindow.removeEventListener(LoginEvent.REGISTER_PRESSED,this.handleRegisterStart);
         this.registerWindow.removeEventListener("closeClicked",this.closeRegisterWindow);
         this.registerWindow = null;
         this._mainMenu.setMenuInteractive(true);
         this._mainMenu.show();
         --GunGameMain.openWindowCount;
      }
      
      private function onLogoutClicked(param1:Event) : *
      {
         if(this.gameSession)
         {
            this.destroyGameSession();
         }
         this._mainMenu.hide();
         localPlayerAccount.destroy();
         localPlayerAccount = new PlayerAccount(new PlayerStats());
         this.showLoginBox();
      }
      
      private function onCustomiseClicked(param1:Event) : *
      {
         this.openCustomiseWindow();
         ++GunGameMain.openWindowCount;
      }
      
      private function openShopWindow() : *
      {
         this.shopWindow = new ShopWindow();
         this.shopWindow.x = 425;
         this.shopWindow.y = 290;
         addChild(this.shopWindow);
      }
      
      private function openCustomiseWindow() : *
      {
         this.customiseWindow = new MainShopWindow();
         addChild(this.customiseWindow);
         this.customiseWindow.addEventListener("backClicked",this.onCustomiseWindowBack);
         this._mainMenu.setMenuInteractive(false);
         this.customiseWindow.addEventListener(DataChangedEvent.CHANGED,this.onCustomiseChanged);
      }
      
      private function onCustomiseWindowBack(param1:Event = null) : *
      {
         removeChild(this.customiseWindow);
         this.customiseWindow.removeEventListener("backClicked",this.onCustomiseWindowBack);
         this.customiseWindow = null;
         this._mainMenu.setMenuInteractive(true);
         this._mainMenu.updatePlayerInfo();
         this._mainMenu.onSubmenuClosed();
         --GunGameMain.openWindowCount;
      }
      
      private function openAppearanceEditor() : *
      {
         this.appearanceEditor = new CustomiseChampionWindow(localPlayerAccount.playerStats.currentSetup);
         this._mainMenu.addChild(this.appearanceEditor);
         this.appearanceEditor.x = 425;
         this.appearanceEditor.y = 300;
         this.appearanceEditor.addEventListener("closeClicked",this.closeAppearanceEditor);
         this.appearanceEditor.addEventListener(DataChangedEvent.CHANGED,this.onAppearanceEditorChanged);
      }
      
      private function onCustomiseChanged(param1:DataChangedEvent) : *
      {
         localPlayerAccount.playerStats.currentSetup.fromString(param1.data);
         localPlayerAccount.saveAccountToServer();
         if(this.gameSession)
         {
            if(GameSession.localPlayerIndex == 0)
            {
               this.gameSession.recvPlayerCurrentSetupChange(GameSession.localPlayerIndex,localPlayerAccount.playerStats.currentSetup.toString());
            }
            else
            {
               GameSession.networkEngine.sendStream.send("recvPlayerCurrentSetupChange",GameSession.localPlayerIndex,localPlayerAccount.playerStats.currentSetup.toString());
            }
         }
      }
      
      private function onAppearanceEditorChanged(param1:DataChangedEvent) : *
      {
         localPlayerAccount.playerStats.currentSetup.fromString(param1.data);
         this.closeAppearanceEditor();
         this._mainMenu.updatePlayerInfo();
         localPlayerAccount.saveAccountToServer();
         if(this.gameSession)
         {
            if(GameSession.localPlayerIndex == 0)
            {
               this.gameSession.recvPlayerCurrentSetupChange(GameSession.localPlayerIndex,localPlayerAccount.playerStats.currentSetup.toString());
            }
            else
            {
               GameSession.networkEngine.sendStream.send("recvPlayerCurrentSetupChange",GameSession.localPlayerIndex,localPlayerAccount.playerStats.currentSetup.toString());
            }
         }
      }
      
      private function closeAppearanceEditor(param1:Event = null) : *
      {
         this.appearanceEditor.destroy();
         this._mainMenu.removeChild(this.appearanceEditor);
         this.appearanceEditor = null;
         this._mainMenu.setMenuInteractive(true);
      }
      
      private function onReturnClicked(param1:Event = null) : *
      {
         this._mainMenu.hide();
         menuDimOverlay.visible = false;
      }
      
      private function onTutorialClicked(param1:Event = null) : *
      {
         this._mainMenu.hide();
         menuDimOverlay.visible = false;
         if(this.gameSession)
         {
            this.destroyGameSession(true);
         }
         this.tutorialConnectingWindow = new ConnectingWindow();
         this.tutorialConnectingWindow.biggertext.text = "Starting tutorial";
         this.tutorialConnectingWindow.statustext.text = "Connecting to server...";
         addChild(this.tutorialConnectingWindow);
         this.tutorialConnectingWindow.backbutton.addEventListener(MouseEvent.CLICK,this.onTutorialConnectingBack);
         this.startTutorial();
         musicManager.changeToElectronic();
      }
      
      private function onCreatedTutorialSuccessfully(param1:Event) : *
      {
         this.captureTransitionSnapshot(this);
         this.removeTutorialConnectingWindow();
      }
      
      private function removeTutorialConnectingWindow() : *
      {
         this.tutorialConnectingWindow.backbutton.removeEventListener(MouseEvent.CLICK,this.onTutorialConnectingBack);
         removeChild(this.tutorialConnectingWindow);
         this.tutorialConnectingWindow = null;
      }
      
      private function onTutorialConnectingBack(param1:MouseEvent) : *
      {
         if(this.gameSession)
         {
            this.destroyGameSession(true,false);
         }
         this.removeTutorialConnectingWindow();
         this._mainMenu.show();
         menuDimOverlay.visible = true;
      }
      
      private function onNewsClicked(param1:Event = null) : *
      {
         this._updateNews = new UpdateNewsWindow();
         this._updateNews.x = 425 + 50;
         this._updateNews.y = 300;
         this._updateNews.alpha = 0;
         this._mainMenu.hideActual(0.2);
         Tweener.addTween(this._updateNews,{
            "alpha":1,
            "x":425,
            "time":0.4,
            "delay":0.2,
            "transition":"easeInOutBack"
         });
         addChild(this._updateNews);
         this._updateNews.addEventListener("closeClicked",this.closeNewsWindow);
         var _loc2_:SharedObject = SharedObject.getLocal("gungame/lastnews","/");
         _loc2_.data.lastid = this._updateNews.latestNewsId;
         _loc2_.flush();
      }
      
      private function closeNewsWindow(param1:Event = null) : *
      {
         var tweenFinished:Function = null;
         var e:Event = param1;
         tweenFinished = function():*
         {
            removeChild(_updateNews);
            _updateNews = null;
            _mainMenu.showActual(0);
         };
         Tweener.addTween(this._updateNews,{
            "alpha":0,
            "x":425 - 50,
            "time":0.4,
            "transition":"easeInOutBack",
            "onComplete":tweenFinished
         });
      }
      
      public function openSettingsWindow(param1:Event = null) : *
      {
         this.settingsWindow = new OptionsWindow();
         addChild(this.settingsWindow);
         this.settingsWindow.x = 425;
         this.settingsWindow.y = 300;
         this.settingsWindow.alpha = 0;
         var _temp_1:* = this.settingsWindow;
         this.settingsWindow.scaleY = 0.5;
         _temp_1.scaleX = 0.5;
         this._mainMenu.hideActual(0.2);
         Tweener.addTween(this.settingsWindow,{
            "alpha":1,
            "scaleX":1,
            "scaleY":1,
            "time":0.4,
            "delay":0.2,
            "transition":"easeInOutBack"
         });
         this.settingsWindow.addEventListener("closeClicked",this.closeSettingsWindow);
      }
      
      private function closeSettingsWindow(param1:Event) : *
      {
         var tweenFinished:Function = null;
         var e:Event = param1;
         tweenFinished = function():*
         {
            settingsWindow.destroy();
            removeChild(settingsWindow);
            settingsWindow = null;
            _mainMenu.showActual(0);
         };
         Tweener.addTween(this.settingsWindow,{
            "alpha":0,
            "scaleX":0.5,
            "scaleY":0.5,
            "time":0.4,
            "transition":"easeInOutBack",
            "onComplete":tweenFinished
         });
      }
      
      private function onClanClicked(param1:Event = null) : *
      {
         if(localPlayerAccount.loggedIn)
         {
            this.clanWindow = new ClanScreen();
            addChild(this.clanWindow);
            this.clanWindow.x = 425;
            this.clanWindow.y = 300;
            this.clanWindow.addEventListener("close",this.onCloseRequested);
         }
         else if(!this.mustRegisterMessageBox)
         {
            this.mustRegisterMessageBox = new MessageBox("Must Register","You must first register an account!","OK",false);
            addChild(this.mustRegisterMessageBox);
            this.mustRegisterMessageBox.x = 425 - this.mustRegisterMessageBox.width / 2;
            this.mustRegisterMessageBox.y = 300 - this.mustRegisterMessageBox.height / 2;
            this.mustRegisterMessageBox.addEventListener("buttonClicked",this.onMustRegisterDismissed);
         }
      }
      
      private function onMustRegisterDismissed(param1:Event) : *
      {
         removeChild(this.mustRegisterMessageBox);
         this.mustRegisterMessageBox.removeEventListener("buttonClicked",this.onMustRegisterDismissed);
         this.mustRegisterMessageBox = null;
      }
      
      private function onCloseRequested(param1:Event) : *
      {
         removeChild(this.clanWindow);
         this.clanWindow = null;
         this._mainMenu.updatePlayerInfo();
      }
      
      public function saveLevelScreenshot() : *
      {
         this.gameSession.currentWorld.gameLayers.champions.visible = false;
         this.gameSession.currentWorld.gameLayers.championsBehind.visible = false;
         this.gameSession.currentWorld.gameLayers.tileLayer.visible = false;
         var _loc1_:BitmapData = new BitmapData(4000,2000,true,16777215);
         _loc1_.draw(this.gameSession.currentWorld.gameLayers);
         var _loc2_:ByteArray = PNGEncoder.encode(_loc1_);
         var _loc3_:FileReference = new FileReference();
         _loc3_.save(_loc2_,".png");
         this.gameSession.currentWorld.gameLayers.champions.visible = true;
         this.gameSession.currentWorld.gameLayers.championsBehind.visible = true;
         this.gameSession.currentWorld.gameLayers.tileLayer.visible = true;
      }
      
      public function loadChampionSpriteSheet(param1:String, param2:Number, param3:Number, param4:Number, param5:Number, param6:Number, param7:Number, param8:Number, param9:Number) : *
      {
         var onComplete:Function = null;
         var path:String = param1;
         var animationTimeGap:Number = param2;
         var runStart:Number = param3;
         var crouchIdleStart:Number = param4;
         var crouchStart:Number = param5;
         var midAirStart:Number = param6;
         var totalFrames:Number = param7;
         var spriteWidth:Number = param8;
         var spriteHeight:Number = param9;
         onComplete = function(param1:Event):void
         {
            $SpriteBMD = param1.target.content.bitmapData;
         };
         $SpriteAnimationTimeGap = animationTimeGap;
         $SpriteRunStart = runStart - 1;
         $SpriteCrouchIdleStart = crouchIdleStart - 1;
         $SpriteCrouchStart = crouchStart - 1;
         $SpriteMidAirStart = midAirStart - 1;
         $SpriteTotalFrames = totalFrames;
         $SpriteWidth = spriteWidth;
         $SpriteHeight = spriteHeight;
         var loader:Loader = new Loader();
         loader.contentLoaderInfo.addEventListener(Event.COMPLETE,onComplete);
         loader.load(new URLRequest("http://www.multiplayer.gg/sprites/" + path));
      }
   }
}

